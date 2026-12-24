package provider

import (
	"errors"
	"reflect"
	"testing"

	C "github.com/metacubex/mihomo/constant"
)

type classicalFakeRule struct {
	payload string
	target  string
}

func (r *classicalFakeRule) RuleType() C.RuleType { return C.DomainSuffix }
func (r *classicalFakeRule) Match(*C.Metadata, C.RuleMatchHelper) (bool, string) {
	return false, ""
}
func (r *classicalFakeRule) Adapter() string         { return r.target }
func (r *classicalFakeRule) Payload() string         { return r.payload }
func (r *classicalFakeRule) ProviderNames() []string { return nil }

func classicalFakeParse(tp, payload, target string, params []string, subRules map[string][]C.Rule) (C.Rule, error) {
	if payload == "reject.example" {
		return nil, errors.New("rejected by fake parser")
	}
	return &classicalFakeRule{payload: payload, target: target}, nil
}

func TestClassicalStrategyDumpPayloadVerbatim(t *testing.T) {
	s := NewClassicalStrategy(classicalFakeParse)
	for _, line := range []string{
		"DOMAIN-SUFFIX,example.com",
		"IP-CIDR,10.0.0.0/8,no-resolve",
		"MATCH,DIRECT",
		"DOMAIN,reject.example",
		"DOMAIN,example.org",
	} {
		s.Insert(line)
	}
	s.FinishInsert()

	want := []string{
		"DOMAIN-SUFFIX,example.com",
		"IP-CIDR,10.0.0.0/8,no-resolve",
		"DOMAIN,example.org",
	}
	if got := s.DumpPayload(); !reflect.DeepEqual(got, want) {
		t.Fatalf("DumpPayload() = %q, want %q", got, want)
	}
	if s.Count() != len(want) {
		t.Fatalf("Count() = %d, want %d", s.Count(), len(want))
	}
	if cap(s.payloadBlob) != len(s.payloadBlob) || cap(s.payloadOffsets) != len(s.payloadOffsets) {
		t.Fatalf("FinishInsert left growth slack: blob cap/len %d/%d offsets cap/len %d/%d",
			cap(s.payloadBlob), len(s.payloadBlob), cap(s.payloadOffsets), len(s.payloadOffsets))
	}

	s.Reset()
	if s.Count() != 0 || s.DumpPayload() != nil {
		t.Fatalf("after Reset Count=%d DumpPayload=%q", s.Count(), s.DumpPayload())
	}
	s.Insert("DOMAIN,after-reset.example")
	if got := s.DumpPayload(); !reflect.DeepEqual(got, []string{"DOMAIN,after-reset.example"}) {
		t.Fatalf("DumpPayload() after Reset+Insert = %q", got)
	}
}

func TestClassicalStrategyPayloadOverflowDisablesSnapshot(t *testing.T) {
	s := NewClassicalStrategy(classicalFakeParse)
	s.appendPayloadWithLimit("abc", 5)
	s.appendPayloadWithLimit("def", 5)
	if !s.payloadOverflow || !s.PayloadOverflow() {
		t.Fatal("payloadOverflow not set after exceeding offset capacity")
	}
	if got := s.DumpPayload(); got != nil {
		t.Fatalf("DumpPayload() after overflow = %q, want nil", got)
	}
	if len(s.payloadBlob) != 0 || len(s.payloadOffsets) != 0 {
		t.Fatal("overflow retained a partial payload")
	}

	s.Reset()
	if s.payloadOverflow || s.PayloadOverflow() {
		t.Fatal("Reset did not clear payloadOverflow")
	}
	s.Insert("DOMAIN,example.com")
	if got := s.DumpPayload(); !reflect.DeepEqual(got, []string{"DOMAIN,example.com"}) {
		t.Fatalf("DumpPayload() after overflow Reset = %q", got)
	}
}
