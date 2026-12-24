package resource

import (
	"context"
	"io"
	"io/fs"
	"os"
	"sync"
	"time"

	"github.com/metacubex/mihomo/common/utils"
	"github.com/metacubex/mihomo/component/slowdown"
	P "github.com/metacubex/mihomo/constant/provider"
	"github.com/metacubex/mihomo/log"

	"github.com/metacubex/fswatch"
	"github.com/samber/lo"
)

type Parser[V any] func([]byte) (V, error)
type BundleFile func() (fs.File, error)

type Fetcher[V any] struct {
	ctx          context.Context
	ctxCancel    context.CancelFunc
	resourceType string
	name         string
	vehicle      P.Vehicle
	bundleFile   BundleFile
	updatedAt    time.Time
	hash         utils.HashType
	parser       Parser[V]
	interval     time.Duration
	onUpdate     func(V)
	watcher      *fswatch.Watcher
	loadBufMutex sync.Mutex
	backoff      slowdown.Backoff
}

func (f *Fetcher[V]) Name() string {
	return f.name
}

func (f *Fetcher[V]) Vehicle() P.Vehicle {
	return f.vehicle
}

func (f *Fetcher[V]) VehicleType() P.VehicleType {
	return f.vehicle.Type()
}

func (f *Fetcher[V]) UpdatedAt() time.Time {
	f.loadBufMutex.Lock()
	defer f.loadBufMutex.Unlock()
	return f.updatedAt
}

func (f *Fetcher[V]) Initial() (V, error) {
	if stat, fErr := os.Stat(f.vehicle.Path()); fErr == nil {
		// local file exists, use it first
		buf, err := os.ReadFile(f.vehicle.Path())
		modTime := stat.ModTime()
		// T619: stamp the load with the file's modTime inside
		// loadBuf's lock. Stamping "now" first and resetting to
		// modTime afterwards left a window where a concurrent
		// UpdatedAt() read reported "just now" for a file that
		// had not changed in hours.
		contents, _, err := f.loadBufAt(buf, utils.MakeHash(buf), false, modTime)

		if err == nil {
			err = f.startPullLoop(time.Since(modTime) > f.interval)
			if err != nil {
				return lo.Empty[V](), err
			}
			return contents, nil
		}
	}

	// parse local file error, fallback to bundle file
	if f.bundleFile != nil {
		// bundle file exists, use it first
		if file, fErr := f.bundleFile(); fErr == nil {
			defer file.Close()
			buf, err := io.ReadAll(file)
			var modTime time.Time
			if stat, sErr := file.Stat(); sErr == nil {
				modTime = stat.ModTime()
			}
			contents, _, err := f.loadBufAt(buf, utils.MakeHash(buf), true, modTime)

			if err == nil {
				log.Infoln("[Provider] %s extract successful from bundle file", f.Name())
				err = f.startPullLoop(time.Since(modTime) > f.interval)
				if err != nil {
					return lo.Empty[V](), err
				}
				return contents, nil
			}
			log.Warnln("[Provider] %s read bundle file error: %s", f.Name(), err.Error())
		} else {
			log.Warnln("[Provider] %s read bundle file error: %s", f.Name(), fErr.Error())
		}
	}

	// parse local file error, fallback to remote
	contents, _, updateErr := f.Update()

	// start the pull loop even if f.Update() failed
	err := f.startPullLoop(false)
	if err != nil {
		return lo.Empty[V](), err
	}

	if updateErr != nil {
		return lo.Empty[V](), updateErr
	}

	return contents, nil
}

func (f *Fetcher[V]) Update() (V, bool, error) {
	return f.update(false)
}

// ManualUpdate is Update for an explicit user action (the
// providers page sync buttons). T639: a manual update that
// succeeds must stamp the check time even when the content is
// unchanged — seeded rule providers are local files, so the
// T619 no-stamp rule left every age label at the file's old
// modTime after a successful tap and the success toast read
// as fake. Background loads (watcher, pull loop, Initial)
// keep using Update and never stamp unchanged content.
func (f *Fetcher[V]) ManualUpdate() (V, bool, error) {
	return f.update(true)
}

func (f *Fetcher[V]) update(manual bool) (V, bool, error) {
	ctx := f.ctx
	if manual {
		ctx = WithManualUpdate(ctx)
	}
	buf, hash, err := f.vehicle.Read(ctx, f.hash)
	if err != nil {
		f.backoff.AddAttempt() // add a failed attempt to backoff
		return lo.Empty[V](), false, err
	}
	return f.loadBufStamp(buf, hash, f.vehicle.Type() != P.File, manual)
}

func (f *Fetcher[V]) SideUpdate(buf []byte) (V, bool, error) {
	return f.loadBuf(buf, utils.MakeHash(buf), true)
}

func (f *Fetcher[V]) loadBuf(buf []byte, hash utils.HashType, updateFile bool) (V, bool, error) {
	return f.loadBufAt(buf, hash, updateFile, time.Now())
}

// loadBufStamp is loadBuf for a manual update: stampUnchanged
// records the successful check time even when the content hash
// is unchanged (T639). The file's mtime moves with the stamp
// so a later Initial (config reload, app restart) reports the
// same age instead of falling back to the pre-tap modTime.
func (f *Fetcher[V]) loadBufStamp(buf []byte, hash utils.HashType, updateFile bool, stampUnchanged bool) (V, bool, error) {
	return f.loadBufAtStamp(buf, hash, updateFile, time.Now(), stampUnchanged)
}

// loadBufAt is loadBuf with the timestamp a content change is
// stamped with. Initial passes the source file's modTime so a
// reload never reports a fresher update than the file on disk.
func (f *Fetcher[V]) loadBufAt(buf []byte, hash utils.HashType, updateFile bool, stamp time.Time) (V, bool, error) {
	return f.loadBufAtStamp(buf, hash, updateFile, stamp, false)
}

func (f *Fetcher[V]) loadBufAtStamp(buf []byte, hash utils.HashType, updateFile bool, stamp time.Time, stampUnchanged bool) (V, bool, error) {
	f.loadBufMutex.Lock()
	defer f.loadBufMutex.Unlock()

	now := stamp
	if f.hash.Equal(hash) {
		if updateFile || stampUnchanged {
			_ = os.Chtimes(f.vehicle.Path(), now, now)
			f.updatedAt = now
		}
		// T619: a file-vehicle load whose content is unchanged
		// (the watcher callback after a same-content write, a
		// repeated Initial on config reload) must not move
		// UpdatedAt to "now" — the content did not update, and
		// bumping it made the providers page alternate between
		// the file's true age and "just now" across refresh
		// cycles. HTTP loads keep the bump: their stamp is the
		// last successful check, which the pull loop's
		// scheduling also reads. A manual update (stampUnchanged,
		// T639) is the one file-vehicle exception: the user
		// explicitly checked, so the check time is the truth
		// the age label should show.
		f.backoff.Reset() // no error, reset backoff
		return lo.Empty[V](), true, nil
	}

	if buf == nil { // f.hash has been changed between f.vehicle.Read but should not happen (cause by concurrent)
		return lo.Empty[V](), true, nil
	}

	contents, err := f.parser(buf)
	if err != nil {
		f.backoff.AddAttempt() // add a failed attempt to backoff
		return lo.Empty[V](), false, err
	}
	f.backoff.Reset() // no error, reset backoff

	if updateFile {
		if err = f.vehicle.Write(buf); err != nil {
			return lo.Empty[V](), false, err
		}
	}
	f.updatedAt = now
	f.hash = hash

	if f.onUpdate != nil {
		f.onUpdate(contents)
	}

	return contents, false, nil
}

func (f *Fetcher[V]) Close() error {
	f.ctxCancel()
	if f.watcher != nil {
		_ = f.watcher.Close()
	}
	return nil
}

func (f *Fetcher[V]) pullLoop(forceUpdate bool) {
	initialInterval := f.interval - time.Since(f.UpdatedAt())
	if initialInterval > f.interval {
		initialInterval = f.interval
	}

	if forceUpdate {
		log.Warnln("[Provider] %s not updated for a long time, force refresh", f.Name())
		f.updateWithLog()
	}
	if attempt := f.backoff.Attempt(); attempt > 0 {
		initialInterval = f.failureRetryInterval(attempt, initialInterval)
	}

	timer := time.NewTimer(initialInterval)
	defer timer.Stop()
	for {
		select {
		case <-timer.C:
			if forceUpdate {
				log.Warnln("[Provider] %s not updated for a long time, force refresh", f.Name())
				forceUpdate = false
			}
			f.updateWithLog()
			interval := f.interval
			if attempt := f.backoff.Attempt(); attempt > 0 {
				interval = f.failureRetryInterval(attempt, interval)
			}
			timer.Reset(interval)
		case <-f.ctx.Done():
			return
		}
	}
}

func (f *Fetcher[V]) startPullLoop(forceUpdate bool) (err error) {
	// pull contents automatically
	if f.vehicle.Type() == P.File {
		// T614: never stack watchers on a re-Initial, and never leak the
		// watcher when Start fails — each one holds an fsnotify fd.
		if f.watcher != nil {
			_ = f.watcher.Close()
			f.watcher = nil
		}
		f.watcher, err = fswatch.NewWatcher(fswatch.Options{
			Path:     []string{f.vehicle.Path()},
			Callback: f.updateCallback,
		})
		if err != nil {
			f.watcher = nil
			return err
		}
		err = f.watcher.Start()
		if err != nil {
			_ = f.watcher.Close()
			f.watcher = nil
			return err
		}
	} else if f.interval > 0 {
		go f.pullLoop(forceUpdate)
	}
	return
}

func (f *Fetcher[V]) updateCallback(path string) {
	f.updateWithLog()
}

func (f *Fetcher[V]) updateWithLog() {
	_, same, err := f.Update()
	if err != nil {
		log.Warnln("[Provider] %s pull error: %s", f.Name(), err.Error())
		return
	}

	if same {
		log.Debugln("[Provider] %s's content doesn't change", f.Name())
		return
	}

	log.Infoln("[Provider] %s's content update", f.Name())
	return
}

// minFailureRetryInterval floors background provider retries: a
// dead DIRECT target must not be re-dialed every minute (device
// evidence: 2613 internal DIRECT i/o timeouts in one day). The
// first failure waits this long, then exponential backoff takes
// over up to the configured interval. Manual updates bypass the
// pull loop entirely and are unaffected.
const minFailureRetryInterval = 5 * time.Minute

func (f *Fetcher[V]) failureRetryInterval(attempt float64, scheduled time.Duration) time.Duration {
	duration := f.backoff.ForAttempt(attempt - 1)
	if duration < minFailureRetryInterval {
		duration = minFailureRetryInterval
	}
	if scheduled > 0 && duration > scheduled && scheduled >= minFailureRetryInterval {
		duration = scheduled
	}
	return duration
}

func NewFetcher[V any](name string, interval time.Duration, vehicle P.Vehicle, bundleFile BundleFile, parser Parser[V], onUpdate func(V)) *Fetcher[V] {
	ctx, cancel := context.WithCancel(context.Background())
	minBackoff := minFailureRetryInterval
	if interval > 0 && interval < minBackoff {
		// Keep Max >= Min for the backoff math; the floor in
		// failureRetryInterval still applies to failures.
		minBackoff = interval
	}
	return &Fetcher[V]{
		ctx:        ctx,
		ctxCancel:  cancel,
		name:       name,
		bundleFile: bundleFile,
		vehicle:    vehicle,
		parser:     parser,
		onUpdate:   onUpdate,
		interval:   interval,
		backoff: slowdown.Backoff{
			Factor: 2,
			Jitter: false,
			Min:    minBackoff,
			Max:    interval,
		},
	}
}
