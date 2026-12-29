// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a ko locale. All the
// messages from the main program should be duplicated here with the same
// function name.

// Ignore issues from commonly used lints in this file.
// ignore_for_file:unnecessary_brace_in_string_interps, unnecessary_new
// ignore_for_file:prefer_single_quotes,comment_references, directives_ordering
// ignore_for_file:annotate_overrides,prefer_generic_function_type_aliases
// ignore_for_file:unused_import, file_names, avoid_escaping_inner_quotes
// ignore_for_file:unnecessary_string_interpolations, unnecessary_string_escapes

import 'package:intl/intl.dart';
import 'package:intl/message_lookup_by_library.dart';

final messages = new MessageLookup();

typedef String MessageIfAbsent(String messageStr, List<dynamic> args);

class MessageLookup extends MessageLookupByLibrary {
  String get localeName => 'ko';

  static String m0(log) => "Angela Mihomo(Mihomo) 로그 분석: ${log}";

  static String m1(error) => "자동 백업 실패: ${error}";

  static String m2(mode) => "전역 기본값 사용 (현재: ${mode})";

  static String m3(count) => "중복이라 건너뜀 (${count})";

  static String m4(count) => "인식 불가라 건너뜀 (${count})";

  static String m5(count) => "추가됨 (${count})";

  static String m6(count, rejected) => "규칙 ${count}개 가져옴, ${rejected}개 인식 불가";

  static String m7(count) =>
      "알림: 규칙 ${count}개가 해외 트래픽을 직접 보낼 수 있습니다. 어떻게 할지는 당신 몫입니다.";

  static String m8(count) => "라우팅 그룹 ${count}개";

  static String m9(version) => "버전 ${version}";

  static String m10(rule, target) => "당신의 규칙과 일치: ${rule} -> ${target}";

  static String m11(count) =>
      "규칙 ${count}개는 커널 데이터(GEOIP/규칙 세트)가 필요합니다. 여기서 추측하지 않습니다";

  static String m12(count) =>
      "모드가 원본 그대로로 돌아가고 여기 규칙 ${count}개가 지워집니다. 변경 기록에서 되돌릴 수 있습니다.";

  static String m13(count) =>
      "사용자 라우팅 규칙 ${count}개가 적용되지 않았습니다(대상 또는 규칙 집합 없음)";

  static String m14(count) => "구독 규칙 ${count}개";

  static String m15(count) => "해석할 수 없는 노드 ${count}개가 제외되었습니다";

  static String m16(count) => "${count}개 실패";

  static String m17(message) => "마지막 생성 실패: ${message}";

  static String m18(count) => "최대 ${count}개의 구독을 병합할 수 있습니다";

  static String m19(count) => "노드 ${count}개";

  static String m20(proxies, duplicates, time) =>
      "노드 ${proxies}개 · 중복 ${duplicates}개 제거 · ${time}";

  static String m21(count) => "프로필 ${count}개 병합";

  static String m22(time) => "${time} 업데이트";

  static String m23(age) => "확인: ${age}";

  static String m24(value) => "평균 ${value}";

  static String m25(count) => "${Intl.plural(count, other: '일')}";

  static String m26(size, count, nodes) =>
      "${size} · ${count}개 기록 · ${nodes}개 노드";

  static String m27(label) =>
      "이 프로필은 \"${label}\"에 병합되어 있습니다. 삭제하면 병합 구독에서 제외됩니다.";

  static String m28(label) => "선택한 ${label} 항목들을 삭제하시겠습니까?";

  static String m29(label) => "선택한 ${label} 항목을 삭제하시겠습니까?";

  static String m30(reason) => "Fake-IP · ${reason}: 실제 IP를 반환합니다";

  static String m31(reason, range) =>
      "Fake-IP · ${reason}: ${range} 대역의 가상 주소를 반환합니다";

  static String m32(ips) => "Hosts 일치: ${ips} 반환 예정";

  static String m33(outbound) => "최종 출구는 \"${outbound}\", 노드가 도메인 확인";

  static String m34(outbound) =>
      "최종 출구는 \"${outbound}\", 노드가 도메인 확인(Hosts 미적용)";

  static String m35(label) => "${label} 항목은 비워둘 수 없습니다";

  static String m36(label) => "${label} 항목이 이미 존재합니다";

  static String m37(name) => "전치 ${name}이(가) 없어 직접 연결합니다";

  static String m38(label) => "${label} 업데이트 완료";

  static String m39(count) => "노드 ${count}개";

  static String m40(latin, sign) => "${latin} · ${sign}의 수호신";

  static String m41(dimension, points) => "${dimension} −${points}";

  static String m42(grade) => "등급 ${grade}";

  static String m43(unlocked, limited, blocked, failed) =>
      "해제 ${unlocked} · 제한 ${limited} · 차단 ${blocked} · 실패 ${failed}";

  static String m44(count) => "${count}회 테스트";

  static String m45(scored, total) => "평가 완료 ${scored} / ${total}";

  static String m46(count) => "${Intl.plural(count, other: '${count}회')}";

  static String m47(count) => "${Intl.plural(count, other: '시간')}";

  static String m48(count) => "아이콘 ${count}개";

  static String m49(inbound, user) => "${inbound} (사용자 ${user})";

  static String m50(score) =>
      "Scamalytics는 이 IP의 웹 트래픽을 직접 관측합니다. 점수 ${score}은(는) 그중 사기로 의심되는 트래픽의 비율을 나타냅니다.";

  static String m51(score, isp) =>
      "Scamalytics는 이 IP의 웹 트래픽을 직접 관측할 수 없습니다. 점수 ${score}은(는) ${isp}이(가) 운영하는 IP 전체의 위험도를 바탕으로 추정한 값입니다.";

  static String m52(port) => "포트 ${port}이(가) 이미 사용 중입니다. 다른 포트를 사용하세요";

  static String m53(code) => "서버가 테스트를 거부했습니다 (오류 ${code})";

  static String m54(lost, total) => "${lost}/${total} 패킷";

  static String m55(name) => "스캔됨: ${name}";

  static String m56(value) => "${value}초";

  static String m57(port) => "포트 ${port}에서 대기 중";

  static String m58(count) => "스트림 ${count}개";

  static String m59(count) => "${count}";

  static String m60(count) => "${count}바이트";

  static String m61(address) => "${address}에서";

  static String m62(count) => "최근 ${count}개만 표시합니다. 결과를 복사하면 모두 볼 수 있습니다";

  static String m63(min, avg, max, jitter) =>
      "왕복 시간: 최소 ${min} / 평균 ${avg} / 최대 ${max} / 지터 ${jitter} ms";

  static String m64(target) => "${target}의 Ping 통계";

  static String m65(sent, received, lost, loss) =>
      "보냄 ${sent}, 받음 ${received}, 손실 ${lost} (${loss}% 손실)";

  static String m66(level) => "${level} 모드는 네트워크 디버깅용입니다. 평소에는 끄는 것을 권장합니다";

  static String m67(version) => "내장 ${version}";

  static String m68(enabled, total) => "${total}개 중 ${enabled}개 사용";

  static String m69(done, total, unlocked) =>
      "${done}/${total} 검사 · 사용 가능 ${unlocked}";

  static String m70(size) => "${size} 확보됨";

  static String m71(index) => "병합 구독 ${index}";

  static String m72(count) => "${Intl.plural(count, other: '분')}";

  static String m73(error) => "규칙 모드/시스템 명시 설정의 적용 상태가 불확실합니다: ${error}";

  static String m74(count) => "${Intl.plural(count, other: '개월')}";

  static String m75(count) => "${count}개";

  static String m76(ip) => "${ip}로 일치";

  static String m77(count) => "새 로그 ${count}개";

  static String m78(added, skipped) => "${added}개 추가, ${skipped}개 건너뜀";

  static String m79(count) => "유효하지 않은 노드 ${count}개를 건너뛰었습니다";

  static String m80(prefix) => "노드 접두사: ${prefix}";

  static String m81(label) => "${label} 항목이 없습니다";

  static String m82(min, max) => "${min}~${max} 사이의 정수를 입력하세요";

  static String m83(label) => "${label} 항목은 숫자여야 합니다";

  static String m84(label) => "${label}만 보기";

  static String m85(label) => "${label} 항목은 1024~49151 사이여야 합니다 (0은 비활성화)";

  static String m86(name, reason) =>
      "프로필 ${name} 자동 업데이트에 실패했습니다. 이유: ${reason}. 해결 방법: 휴대폰 네트워크로 웹페이지가 열리는지, 구독 링크가 만료되지 않았는지(제공업체에 확인) 확인하세요. 급하면 이 프로필의 업데이트 버튼을 눌러 수동으로 업데이트할 수 있습니다.";

  static String m87(count) => "그 외 ${count}개 프로필도 업데이트에 실패했습니다.";

  static String m88(statusCode) =>
      "프로필 가져오기에 실패했습니다. 네트워크 상태를 확인하거나 구독 링크를 재설정해 보세요 ( HTTP 오류 코드: ${statusCode} )";

  static String m89(reason) =>
      "프로필을 전환하지 못했고 현재 프로필은 변경되지 않았습니다. 이유: ${reason}. 해결 방법: 이 프로필을 다시 가져온 뒤 전환하세요. 구독 프로필은 먼저 최신 내용으로 업데이트하세요. 계속 실패하면 이 안내의 스크린샷을 보내 주세요.";

  static String m90(reason) =>
      "새 프로필로 전환하지 못해 이전 프로필로 되돌렸습니다. 이유: ${reason}. 해결 방법: 이 프로필을 다시 가져온 뒤 전환하세요. 구독 프로필은 먼저 최신 내용으로 업데이트하세요. 계속 실패하면 이 안내의 스크린샷을 보내 주세요.";

  static String m91(changed, unchanged, skipped) =>
      "구독 동기화 완료: 업데이트 ${changed}개, 최신 상태 ${unchanged}개, 건너뜀 ${skipped}개";

  static String m92(changed, unchanged, skipped, failed) =>
      "구독 동기화 완료: 업데이트 ${changed}개, 최신 상태 ${unchanged}개, 건너뜀 ${skipped}개, 실패 ${failed}개";

  static String m93(name, reason) =>
      "프로필 ${name} 업데이트에 실패했습니다. 이유: ${reason}. 해결 방법: 휴대폰 네트워크로 웹페이지가 열리는지, 구독 링크가 만료되지 않았는지(제공업체에 확인) 확인한 뒤 이 프로필의 업데이트 버튼을 눌러 다시 시도하세요.";

  static String m94(name) =>
      "${name}은(는) 서명 번들 규칙 세트입니다. 업로드한 내용은 사용되지 않았고 서명 버전이 그대로 적용됩니다";

  static String m95(name) => "${name} 불러옴";

  static String m96(name) => "${name} 업데이트 완료";

  static String m97(name) => "${name}은(는) 이미 최신입니다";

  static String m98(count) => "제공자 ${count}개";

  static String m99(count) => "프로바이더를 업데이트했습니다(${count}개)";

  static String m100(count) => "프록시 세트를 업데이트했습니다(${count}개)";

  static String m101(count) => "규칙 세트를 업데이트했습니다(${count}개)";

  static String m102(changed, verified) =>
      "제공자 ${changed}개를 업데이트하고 ${verified}개는 최신임을 확인했습니다";

  static String m103(changed, verified) =>
      "프록시 세트 ${changed}개를 업데이트하고 ${verified}개는 최신임을 확인했습니다";

  static String m104(changed, verified) =>
      "규칙 세트 ${changed}개를 업데이트하고 ${verified}개는 최신임을 확인했습니다";

  static String m105(count) => "제공자 ${count}개를 확인했습니다. 모두 최신입니다";

  static String m106(count) => "프록시 세트 ${count}개를 확인했습니다. 모두 최신입니다";

  static String m107(count) => "규칙 세트 ${count}개를 확인했습니다. 모두 최신입니다";

  static String m108(terms) =>
      "Cloudflare에 새 WARP 기기를 등록합니다. 계속하면 ${terms}에 동의하는 것으로 간주됩니다.";

  static String m109(size) => "백업을 다운로드하는 중(${size})…";

  static String m110(count) => "${count}개 추가";

  static String m111(count) => "${count}개 제거";

  static String m112(index, time) => "규칙 #${index}에서 확인 · ${time} ms";

  static String m113(ips) => "Hosts 일치: ${ips}";

  static String m114(total, index) => "총 ${total}개 규칙 중 #${index} 일치";

  static String m115(total) => "총 ${total}개 규칙";

  static String m116(count) => "규칙 ${count}개";

  static String m117(count, group) => "규칙 ${count}개, ${group} 그룹에 포함됨";

  static String m118(rule) =>
      "${rule}\n\n이 프로필의 추가 규칙 맨 앞에 들어가고(덮어쓰기 켜짐) 즉시 적용됩니다. 다른 것은 바뀌지 않습니다.";

  static String m119(name) =>
      "불러오기에 실패했습니다: 프로필이 규칙 집합 \'${name}\'을(를) 참조하지만 최종 설정에 그 규칙 집합이 없어 커널이 불러올 수 없습니다. 해결 방법: ① 구독 자체에 이 참조가 포함되어 있으면 제공업체에 rule-providers 구간이 완전히 포함된 설정을 요청하거나 다른 완전한 프로필을 가져오세요. ② DNS 설정에 남은 참조일 수도 있습니다. \'더보기 → 코어 설정 → DNS\'에서 fake-ip-filter와 nameserver-policy를 확인하고 \'${name}\'이(가) 포함된 항목을 삭제한 뒤 다시 시도하세요.";

  static String m120(count) => "규칙 ${count}개 확인";

  static String m121(count) => "${count}개 제거됨";

  static String m122(count) => "${count}개 선택됨";

  static String m123(reason) =>
      "서비스를 시작하거나 중지하지 못했습니다. 이유: ${reason}. 해결 방법: 이유에 포트가 이미 사용 중이라고 나오면 그 포트를 쓰는 다른 프록시 앱을 닫거나 \'더보기 → 코어 설정 → 일반\'에서 다른 포트로 바꾸어 다시 시도하세요. 이유가 프로필과 관련되면 정상적으로 가져올 수 있는 프로필로 전환하세요. 계속 실패하면 앱을 완전히 종료했다가 다시 여세요.";

  static String m124(count) => "다중은 ${count}개의 병렬 연결로 대역폭을 채웁니다";

  static String m125(provider) =>
      "아웃바운드가 ${provider} 속도 테스트를 차단하고 있을 수 있습니다. 측정 소스나 아웃바운드를 바꿔 보세요.";

  static String m126(protocol, fallback) =>
      "${protocol}를 사용할 수 없어 ${fallback}로 전환했습니다";

  static String m127(count) => "${count}개 연결";

  static String m128(provider) => "${provider}(으)로 전환";

  static String m129(size) => "${size} 확보됨";

  static String m130(error) => "이 설정이 현재 프로필에 적용되었는지 확인할 수 없습니다: ${error}";

  static String m131(error) => "Tailscale 설정을 적용할 수 없었습니다: ${error}";

  static String m132(name) =>
      "출구가 활성화됐습니다: 인터넷 트래픽은 ${name}(으)로 나갑니다. 프록시 라우팅은 일시 중지되고 LAN은 직접 연결로 유지됩니다. \'없음\'을 선택하면 프록시 라우팅이 복원됩니다";

  static String m133(name) =>
      "출구 ${name} 선택됨, 미검증: 아무 웹페이지나 열어 보세요. 출구를 거치는 것이 확인되면 여기에 \"출구 적용 중\"으로 표시됩니다.";

  static String m134(name) => "비어 있음 = 자동(${name}). 그대로 두세요.";

  static String m135(days) =>
      "이 기기 키가 ${days}일 후 만료되어 연결이 끊깁니다. 관리 콘솔에서 이 기기의 키 만료를 끄거나, 그 전에 다시 로그인하세요.";

  static String m136(detail) => "최근 연결 시도가 실패했습니다: ${detail}";

  static String m137(front) => "Tailscale 자체 연결은 현재 다음을 거칩니다: ${front}";

  static String m138(error) => "로그아웃할 수 없었습니다: ${error}";

  static String m139(suffix) => "MagicDNS 이름은 .${suffix}(으)로 끝납니다";

  static String m140(count) => "오프라인 ${count}";

  static String m141(count) => "온라인 ${count}";

  static String m142(region, ms) => "DERP ${region} 경유 - ${ms} ms";

  static String m143(ms) => "직접 - ${ms} ms";

  static String m144(ms) => "peer 릴레이 경유 - ${ms} ms";

  static String m145(ip) => "이 기기: ${ip}";

  static String m146(count) => "서브넷 경로 ${count}개";

  static String m147(reason) =>
      "업데이트 다운로드에 실패했습니다. 이유: ${reason}. 해결 방법: 네트워크를 확인한 뒤 업데이트 확인에서 다시 시도하세요. 계속 실패하면 GitHub 릴리스 페이지에서 패키지를 다운로드하세요.";

  static String m148(reason) =>
      "설치 프로그램을 시작할 수 없습니다. 이유: ${reason}. 해결 방법: 앱 캐시 폴더에서 다운로드한 파일을 직접 열거나, GitHub 릴리스 페이지에서 패키지를 다운로드해 수동으로 설치하세요.";

  static String m149(success, failed) =>
      "업데이트 완료: 성공 ${success}개, 실패 ${failed}개";

  static String m150(changed, verified, failed) =>
      "업데이트 완료: 업데이트 ${changed}개, 최신 확인 ${verified}개, 실패 ${failed}개";

  static String m151(label) => "${label} 항목은 올바른 URL이어야 합니다";

  static String m152(count) => "${Intl.plural(count, other: '년')}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "about": MessageLookupByLibrary.simpleMessage("정보"),
    "accessControl": MessageLookupByLibrary.simpleMessage("액세스 제어"),
    "accessControlAllowDesc": MessageLookupByLibrary.simpleMessage(
      "선택한 앱만 VPN을 통해 연결",
    ),
    "accessControlDesc": MessageLookupByLibrary.simpleMessage("앱 허용/차단 목록 설정"),
    "accessControlNotAllowDesc": MessageLookupByLibrary.simpleMessage(
      "선택한 앱은 VPN 연결에서 제외",
    ),
    "accessGuideAppListBody": MessageLookupByLibrary.simpleMessage(
      "이전 화면의 앱 목록을 만들려면 이 앱은 Android의 QUERY_ALL_PACKAGES 권한을 선언해야 하며, 이 권한으로 이 기기에 설치된 앱을 열거할 수 있습니다. 가져오는 것은 이름과 패키지 이름뿐, 그 이상은 없습니다. 이 능력이 없으면 앱별 라우팅이 불가능합니다. 어떤 앱이 있는지 알아야 선택할 수 있고, 코어도 각 연결을 시작한 앱과 대응시켜야 하기 때문입니다. 설치된 앱 목록은 이 기기에서만 읽고 사용하며 이 기능만을 위해 쓰입니다. 업로드하거나 공유하거나 백업이나 로그에 기록하지 않습니다.",
    ),
    "accessGuideAppListTitle": MessageLookupByLibrary.simpleMessage(
      "이 앱이 설치된 앱을 볼 수 있는 이유",
    ),
    "accessGuideTitle": MessageLookupByLibrary.simpleMessage("앱별 라우팅 안내"),
    "accessGuideWhatBody": MessageLookupByLibrary.simpleMessage(
      "앱별 라우팅을 사용하면 앱마다 트래픽을 프록시로 보낼지 직접 연결할지 정할 수 있습니다. \'앱 액세스 제어\'를 켜고 모드(허용 목록: 선택한 앱만 VPN 터널 사용 / 차단 목록: 선택한 앱을 제외한 모든 앱)를 고른 뒤 앱을 선택하세요. 선택하지 않은 앱은 모드의 기본 규칙을 따릅니다. VPN이 이미 실행 중이면 스위치·모드·목록 변경은 재연결해야 실제로 적용됩니다. 페이지에 원터치 재연결 안내가 표시됩니다.",
    ),
    "accessGuideWhatTitle": MessageLookupByLibrary.simpleMessage("앱별 라우팅이란?"),
    "accessPendingReconnect": MessageLookupByLibrary.simpleMessage(
      "변경 사항은 재연결 후 적용됩니다",
    ),
    "accessReconnectNow": MessageLookupByLibrary.simpleMessage("지금 재연결"),
    "account": MessageLookupByLibrary.simpleMessage("계정"),
    "action": MessageLookupByLibrary.simpleMessage("작업"),
    "action_mode": MessageLookupByLibrary.simpleMessage("모드 전환"),
    "action_proxy": MessageLookupByLibrary.simpleMessage("시스템 프록시"),
    "action_start": MessageLookupByLibrary.simpleMessage("시작 / 정지"),
    "action_tun": MessageLookupByLibrary.simpleMessage("가상 어댑터 (TUN)"),
    "action_view": MessageLookupByLibrary.simpleMessage("표시 / 숨기기"),
    "activeGoroutines": MessageLookupByLibrary.simpleMessage("고루틴 수"),
    "add": MessageLookupByLibrary.simpleMessage("추가"),
    "addBundleMember": MessageLookupByLibrary.simpleMessage("구성원 추가"),
    "addNode": MessageLookupByLibrary.simpleMessage("노드 추가"),
    "addNodeDesc": MessageLookupByLibrary.simpleMessage("클립보드·QR·파일·수동 추가"),
    "addProfile": MessageLookupByLibrary.simpleMessage("프로필 추가"),
    "addRegion": MessageLookupByLibrary.simpleMessage("지역 추가"),
    "addRoute": MessageLookupByLibrary.simpleMessage("라우팅 관리"),
    "addRule": MessageLookupByLibrary.simpleMessage("규칙 추가"),
    "addRuleFromConnection": MessageLookupByLibrary.simpleMessage(
      "이 대상에 규칙 추가",
    ),
    "addRuleSet": MessageLookupByLibrary.simpleMessage("규칙 세트 추가"),
    "addTunnel": MessageLookupByLibrary.simpleMessage("포워딩 추가"),
    "addUser": MessageLookupByLibrary.simpleMessage("사용자 추가"),
    "addedOriginRules": MessageLookupByLibrary.simpleMessage("원래 규칙에 추가"),
    "address": MessageLookupByLibrary.simpleMessage("주소"),
    "addressHelp": MessageLookupByLibrary.simpleMessage("WebDAV 서버 주소"),
    "addressTip": MessageLookupByLibrary.simpleMessage(
      "http:// 또는 https://로 시작하는 완전한 WebDAV 주소를 입력하세요.",
    ),
    "adminAutoLaunch": MessageLookupByLibrary.simpleMessage("관리자 권한 자동 시작"),
    "adminAutoLaunchDesc": MessageLookupByLibrary.simpleMessage(
      "관리자 모드로 부팅 시 자동 실행",
    ),
    "advancedSettings": MessageLookupByLibrary.simpleMessage("고급 설정"),
    "ageCipherText": MessageLookupByLibrary.simpleMessage(
      "암호문 (-----BEGIN AGE ENCRYPTED FILE-----)",
    ),
    "ageDecryptFailed": MessageLookupByLibrary.simpleMessage(
      "복호화에 실패했습니다. 비밀 키가 이 데이터와 맞고 완전한지 확인한 뒤 다시 시도하세요.",
    ),
    "ageEncryptFailed": MessageLookupByLibrary.simpleMessage(
      "암호화에 실패했습니다. 각 수신자 공개 키가 완전하고 유효한지 확인한 뒤 다시 시도하세요.",
    ),
    "ageFileTooLarge": MessageLookupByLibrary.simpleMessage(
      "파일이 너무 큽니다 (최대 8MB)",
    ),
    "ageGenerateKeyPair": MessageLookupByLibrary.simpleMessage("새 키 쌍"),
    "ageInputRequired": MessageLookupByLibrary.simpleMessage(
      "내용을 입력하거나 파일을 선택하세요",
    ),
    "ageKeyGenerateTitle": MessageLookupByLibrary.simpleMessage("Age Key 생성"),
    "ageKeyHybridTip": MessageLookupByLibrary.simpleMessage(
      "양자 내성 하이브리드 키입니다. 더 안전하지만 공개 키가 길고 age v1.3 이상이 필요합니다.",
    ),
    "ageKeyPairGeneratedSuccess": MessageLookupByLibrary.simpleMessage(
      "X25519 키 쌍이 생성되었습니다. 잘 보관하세요",
    ),
    "ageKeyType": MessageLookupByLibrary.simpleMessage("키 유형"),
    "ageNotEncrypted": MessageLookupByLibrary.simpleMessage("Age 암호화 형식이 아닙니다"),
    "ageOutput": MessageLookupByLibrary.simpleMessage("결과"),
    "agePlainText": MessageLookupByLibrary.simpleMessage("평문"),
    "agePrivateKeyLabel": MessageLookupByLibrary.simpleMessage("Age 개인키"),
    "agePrivateKeyRequired": MessageLookupByLibrary.simpleMessage(
      "올바른 Age 개인키를 먼저 입력하세요",
    ),
    "agePublicKeyLabel": MessageLookupByLibrary.simpleMessage("Age 공개키"),
    "ageRecipientRequired": MessageLookupByLibrary.simpleMessage(
      "수신자 공개 키를 하나 이상 입력하세요",
    ),
    "ageRecipients": MessageLookupByLibrary.simpleMessage("수신자 공개 키"),
    "ageRecipientsHint": MessageLookupByLibrary.simpleMessage(
      "여러 개 가능, 한 줄에 age1… 키 하나",
    ),
    "ageSecretKeyInvalidValidationDesc": MessageLookupByLibrary.simpleMessage(
      "유효한 Age 개인키를 입력하세요 (AGE-SECRET-KEY-로 시작해야 함)",
    ),
    "ageSecretKeyOptional": MessageLookupByLibrary.simpleMessage(
      "Age 개인키 (선택사항)",
    ),
    "ageTabDecrypt": MessageLookupByLibrary.simpleMessage("복호화"),
    "ageTabEncrypt": MessageLookupByLibrary.simpleMessage("암호화"),
    "ageTabKeys": MessageLookupByLibrary.simpleMessage("키"),
    "ageTool": MessageLookupByLibrary.simpleMessage("Age 암호화/복호화"),
    "ageToolDesc": MessageLookupByLibrary.simpleMessage(
      "Age 키를 만들고, 텍스트나 설정을 지정한 상대에게만 암호화해 보내거나, 받은 것을 복호화합니다",
    ),
    "ageToolDescShort": MessageLookupByLibrary.simpleMessage(
      "키 생성, 텍스트와 설정 암호화",
    ),
    "ageToolTip": MessageLookupByLibrary.simpleMessage(
      "모든 작업은 기기에서 처리되며 개인 키는 저장·전송되지 않습니다.",
    ),
    "ageUseForEncrypt": MessageLookupByLibrary.simpleMessage("암호화에 사용"),
    "ageUseProfileKey": MessageLookupByLibrary.simpleMessage("현재 설정의 개인 키 사용"),
    "ago": MessageLookupByLibrary.simpleMessage("전"),
    "agree": MessageLookupByLibrary.simpleMessage("동의함"),
    "allApps": MessageLookupByLibrary.simpleMessage("모든 앱"),
    "allocatedMemory": MessageLookupByLibrary.simpleMessage("할당됨"),
    "allowBypass": MessageLookupByLibrary.simpleMessage("VPN 우회 허용"),
    "allowBypassDesc": MessageLookupByLibrary.simpleMessage(
      "특정 앱의 VPN 우회 연결 허용",
    ),
    "allowDirectQuic": MessageLookupByLibrary.simpleMessage("직접 QUIC 허용"),
    "allowDirectQuicDesc": MessageLookupByLibrary.simpleMessage(
      "직접 QUIC 허용, 프록시 QUIC만 차단",
    ),
    "allowLan": MessageLookupByLibrary.simpleMessage("LAN 허용"),
    "allowLanDesc": MessageLookupByLibrary.simpleMessage(
      "로컬 네트워크(LAN)를 통한 프록시 접속 허용",
    ),
    "alreadyInWhitelist": MessageLookupByLibrary.simpleMessage(
      "이미 배터리 최적화 예외 목록에 등록되어 있습니다",
    ),
    "alwaysShowTitleBar": MessageLookupByLibrary.simpleMessage("제목 표시줄 버튼"),
    "alwaysShowTitleBarDesc": MessageLookupByLibrary.simpleMessage(
      "상단 오른쪽 제목 표시줄 버튼 항상 표시",
    ),
    "analyzeLogPrompt": m0,
    "app": MessageLookupByLibrary.simpleMessage("앱"),
    "appAccessControl": MessageLookupByLibrary.simpleMessage("앱 액세스 제어"),
    "appAccessControlDesc": MessageLookupByLibrary.simpleMessage(
      "앱마다 프록시를 거칠지 직접 연결할지 지정합니다",
    ),
    "appDesc": MessageLookupByLibrary.simpleMessage("앱 관련 설정 관리"),
    "appearancePreview": MessageLookupByLibrary.simpleMessage("모양 미리보기"),
    "application": MessageLookupByLibrary.simpleMessage("애플리케이션"),
    "applicationDesc": MessageLookupByLibrary.simpleMessage("앱 설정 변경"),
    "applyManaged": MessageLookupByLibrary.simpleMessage("관리 모드 구성에 적용"),
    "applyManagedDesc": MessageLookupByLibrary.simpleMessage(
      "관리 모드의 모든 구성에 동시에 적용됩니다",
    ),
    "authorized": MessageLookupByLibrary.simpleMessage("인증됨"),
    "auto": MessageLookupByLibrary.simpleMessage("자동"),
    "autoBackup": MessageLookupByLibrary.simpleMessage("자동 백업"),
    "autoBackupDesc": MessageLookupByLibrary.simpleMessage("프로필 변경 시 자동 백업"),
    "autoBackupFailed": m1,
    "autoBackupNeedsPassword": MessageLookupByLibrary.simpleMessage(
      "자동 백업을 건너뛰었습니다: 먼저 백업 비밀번호를 설정하세요 (암호화되지 않은 업로드는 차단됩니다)",
    ),
    "autoBackupSuccess": MessageLookupByLibrary.simpleMessage(
      "WebDAV에 자동 백업했습니다",
    ),
    "autoCheckUpdate": MessageLookupByLibrary.simpleMessage("자동 업데이트 확인"),
    "autoCheckUpdateDesc": MessageLookupByLibrary.simpleMessage(
      "앱 실행 시 업데이트 자동 확인",
    ),
    "autoCloseConnections": MessageLookupByLibrary.simpleMessage("연결 자동 종료"),
    "autoCloseConnectionsDesc": MessageLookupByLibrary.simpleMessage(
      "노드 변경 시 기존 연결 자동 끊기",
    ),
    "autoLaunch": MessageLookupByLibrary.simpleMessage("자동 시작"),
    "autoLaunchDesc": MessageLookupByLibrary.simpleMessage("시스템 부팅 시 앱 자동 시작"),
    "autoLaunchFailed": MessageLookupByLibrary.simpleMessage(
      "자동 실행 설정이 적용되지 않아 실제 상태로 복원했습니다",
    ),
    "autoLaunchStaleFailed": MessageLookupByLibrary.simpleMessage(
      "자동 실행 작업이 여전히 이전 경로를 가리키며 스스로 복구하지 못했습니다. 설정에서 자동 실행을 껐다 켜고 프롬프트를 허용하세요",
    ),
    "autoRun": MessageLookupByLibrary.simpleMessage("자동 연결"),
    "autoRunDesc": MessageLookupByLibrary.simpleMessage("앱 실행 시 자동으로 프록시 연결"),
    "autoScroll": MessageLookupByLibrary.simpleMessage("자동 스크롤"),
    "autoSetSystemDns": MessageLookupByLibrary.simpleMessage("시스템 DNS 자동 설정"),
    "autoStickyHeader": MessageLookupByLibrary.simpleMessage("펼침 고정"),
    "autoUpdate": MessageLookupByLibrary.simpleMessage("자동 업데이트"),
    "autoUpdateDesc": MessageLookupByLibrary.simpleMessage("설정 간격으로 자동 업데이트"),
    "autoUpdateInterval": MessageLookupByLibrary.simpleMessage(
      "자동 업데이트 간격 (분)",
    ),
    "autonomousActivateCustom": MessageLookupByLibrary.simpleMessage(
      "사용자 지정으로 전환",
    ),
    "autonomousAddRule": MessageLookupByLibrary.simpleMessage("규칙 추가"),
    "autonomousBaseMode": MessageLookupByLibrary.simpleMessage("기본 모드"),
    "autonomousBundleLocked": MessageLookupByLibrary.simpleMessage(
      "번들의 관리형 라우팅은 이미 내장되어 있습니다. 그 위에 사용자 규칙을 얹을 수 있습니다",
    ),
    "autonomousCategoryScope": MessageLookupByLibrary.simpleMessage("적용 범위"),
    "autonomousCategoryTools": MessageLookupByLibrary.simpleMessage(
      "가져오기 및 내보내기",
    ),
    "autonomousConditionDomain": MessageLookupByLibrary.simpleMessage("도메인"),
    "autonomousConditionDomainKeyword": MessageLookupByLibrary.simpleMessage(
      "도메인 키워드",
    ),
    "autonomousConditionDomainRegex": MessageLookupByLibrary.simpleMessage(
      "도메인 정규식",
    ),
    "autonomousConditionDomainSuffix": MessageLookupByLibrary.simpleMessage(
      "도메인 접미사",
    ),
    "autonomousConditionGeoip": MessageLookupByLibrary.simpleMessage(
      "국가/지역(GEOIP)",
    ),
    "autonomousConditionGeosite": MessageLookupByLibrary.simpleMessage(
      "사이트 분류(GEOSITE)",
    ),
    "autonomousConditionIpCidr": MessageLookupByLibrary.simpleMessage(
      "IP 범위(CIDR)",
    ),
    "autonomousConditionIpCidr6": MessageLookupByLibrary.simpleMessage(
      "IPv6 범위 (CIDR)",
    ),
    "autonomousConditionNetwork": MessageLookupByLibrary.simpleMessage(
      "네트워크(tcp/udp)",
    ),
    "autonomousConditionPackage": MessageLookupByLibrary.simpleMessage(
      "앱 패키지 이름",
    ),
    "autonomousConditionPort": MessageLookupByLibrary.simpleMessage("포트"),
    "autonomousConditionProcess": MessageLookupByLibrary.simpleMessage(
      "앱/프로세스",
    ),
    "autonomousConditionRuleSet": MessageLookupByLibrary.simpleMessage("규칙 집합"),
    "autonomousCurrentEffective": MessageLookupByLibrary.simpleMessage(
      "현재 적용 중",
    ),
    "autonomousCustom": MessageLookupByLibrary.simpleMessage("사용자 지정 라우팅"),
    "autonomousCustomDesc": MessageLookupByLibrary.simpleMessage(
      "당신의 규칙이 먼저, 나머지는 기본 모드를 따릅니다",
    ),
    "autonomousDiversionAction": MessageLookupByLibrary.simpleMessage("보낼 곳"),
    "autonomousDiversionActionCurrent": MessageLookupByLibrary.simpleMessage(
      "현재 선택",
    ),
    "autonomousDiversionActionGroup": MessageLookupByLibrary.simpleMessage(
      "지정 그룹",
    ),
    "autonomousDiversionActionProxy": MessageLookupByLibrary.simpleMessage(
      "프록시",
    ),
    "autonomousDiversionAddCondition": MessageLookupByLibrary.simpleMessage(
      "조건 추가",
    ),
    "autonomousDiversionConditions": MessageLookupByLibrary.simpleMessage("조건"),
    "autonomousDiversionGroupAdd": MessageLookupByLibrary.simpleMessage(
      "라우팅 그룹 추가",
    ),
    "autonomousDiversionGroupEdit": MessageLookupByLibrary.simpleMessage(
      "라우팅 그룹 편집",
    ),
    "autonomousDiversionGroupEmpty": MessageLookupByLibrary.simpleMessage(
      "아직 라우팅 그룹이 없습니다. 추가하면 한 종류의 트래픽을 한 방향으로 보낼 수 있습니다.",
    ),
    "autonomousDiversionGroupName": MessageLookupByLibrary.simpleMessage(
      "그룹 이름",
    ),
    "autonomousDiversionGroups": MessageLookupByLibrary.simpleMessage("라우팅 그룹"),
    "autonomousDiversionGroupsDesc": MessageLookupByLibrary.simpleMessage(
      "조건 묶음에 대상 하나. 순서가 우선순위입니다.",
    ),
    "autonomousDiversionHidden": MessageLookupByLibrary.simpleMessage(
      "프록시 페이지에서 숨김",
    ),
    "autonomousDiversionInvalid": MessageLookupByLibrary.simpleMessage(
      "이름, 조건 최소 하나, 대상을 입력하세요.",
    ),
    "autonomousDiversionLogic": MessageLookupByLibrary.simpleMessage("조건 관계"),
    "autonomousDiversionLogicAnd": MessageLookupByLibrary.simpleMessage(
      "모두 일치(AND)",
    ),
    "autonomousDiversionLogicOr": MessageLookupByLibrary.simpleMessage(
      "하나라도 일치(OR)",
    ),
    "autonomousDiversionTargetGroup": MessageLookupByLibrary.simpleMessage(
      "지정 그룹 이름",
    ),
    "autonomousDragToReorder": MessageLookupByLibrary.simpleMessage(
      "드래그하여 순서 변경",
    ),
    "autonomousDuplicateRule": MessageLookupByLibrary.simpleMessage(
      "동일한 규칙이 이미 있습니다",
    ),
    "autonomousEditRule": MessageLookupByLibrary.simpleMessage("규칙 편집"),
    "autonomousExport": MessageLookupByLibrary.simpleMessage("규칙 내보내기"),
    "autonomousExported": MessageLookupByLibrary.simpleMessage("클립보드에 복사됨"),
    "autonomousFollowGlobal": MessageLookupByLibrary.simpleMessage("전역 따르기"),
    "autonomousFollowGlobalDesc": m2,
    "autonomousFromGlobal": MessageLookupByLibrary.simpleMessage("전역 기본값에서"),
    "autonomousGenerateRule": MessageLookupByLibrary.simpleMessage("라우팅 규칙 생성"),
    "autonomousGenerateRuleDesc": MessageLookupByLibrary.simpleMessage(
      "이 연결에서 미리 채워졌습니다. 확인하고 대상을 고른 뒤 저장하세요。",
    ),
    "autonomousGenerateRuleNoProfile": MessageLookupByLibrary.simpleMessage(
      "먼저 프로필을 선택한 뒤 연결에서 규칙을 생성하세요.",
    ),
    "autonomousGenerateRuleSaved": MessageLookupByLibrary.simpleMessage(
      "이 프로필의 사용자 지정 라우팅에 규칙을 추가했습니다",
    ),
    "autonomousGlobal": MessageLookupByLibrary.simpleMessage("전역 기본값"),
    "autonomousGlobalDesc": MessageLookupByLibrary.simpleMessage(
      "자체 선택이 없는 모든 프로필에 적용됩니다",
    ),
    "autonomousGuideGroupsBody": MessageLookupByLibrary.simpleMessage(
      "무엇: 여러 조건을 한 그룹으로 묶어 한 방향으로 보냅니다. 기본: 프리셋은 꺼짐. 방법: 프리셋을 켜거나 직접 그룹을 추가하세요. 순서가 우선순위입니다. 효과: 사용자 모드에서 일반 규칙보다 먼저 적용됩니다. 문제: 없는 프록시 그룹을 가리키면 트래픽이 흐르지 않습니다.",
    ),
    "autonomousGuideGroupsTitle": MessageLookupByLibrary.simpleMessage(
      "분류 그룹과 프리셋",
    ),
    "autonomousGuideInboundBody": MessageLookupByLibrary.simpleMessage(
      "무엇: 어떤 앱이 프록시에 들어갈지 정합니다. 기본: 앱별 설정을 따릅니다. 방법: Android는 패키지명, 데스크톱은 프로세스명을 허용 또는 거부 목록으로 적으세요. 효과: 거부된 앱은 아웃바운드 규칙 전에 직접 연결됩니다. 문제: 이름이 틀리면 맞지 않을 뿐입니다.",
    ),
    "autonomousGuideInboundTitle": MessageLookupByLibrary.simpleMessage(
      "인바운드 분류",
    ),
    "autonomousGuideManagedBody": MessageLookupByLibrary.simpleMessage(
      "무엇: 관리 라우팅이 켜지기 전에 미리보기가 조정될 것, 검증할 수 없는 것, 건드리지 않을 것을 나열합니다.\n기본값: 검증할 수 없는 규칙은 그대로 둡니다.\n방법: 세 가지 분류를 읽은 뒤 확인하거나 취소하세요. 취소하면 아무것도 바뀌지 않습니다.\n영향: 해외 직접 트래픽은 프록시로 이동합니다. 중국 직접, 수동 선택, 노드는 그대로입니다.\n문제 해결: 번들 프로필의 관리 라우팅은 내장되어 있습니다. 대신 그 위에 사용자 지정 규칙을 겹치세요.",
    ),
    "autonomousGuideManagedTitle": MessageLookupByLibrary.simpleMessage(
      "관리형 미리보기",
    ),
    "autonomousGuideModesBody": MessageLookupByLibrary.simpleMessage(
      "무엇: \'원본 그대로 사용\'은 구독을 적힌 그대로 실행합니다. \'관리\'는 중국 트래픽은 직접, 나머지는 프록시를 거치게 하며, 미리보기와 확인 후에만 켜집니다. \'사용자 지정\'은 내 규칙을 먼저 두고 그 아래에 원본 그대로 또는 관리를 둡니다.\n기본값: 원본 그대로 — 선택하기 전까지 아무것도 다시 쓰이지 않습니다.\n방법: 이 페이지에서 모드를 고릅니다. 프로필은 전역 기본값을 따르거나 자체 선택을 가질 수 있습니다.\n영향: 이 선택은 내 소유의 층입니다. 구독 파일 자체는 절대 편집되지 않습니다.\n문제 해결: 트래픽이 이상해 보이면 먼저 페이지 상단의 현재 유효한 모드를 확인하세요.",
    ),
    "autonomousGuideModesTitle": MessageLookupByLibrary.simpleMessage(
      "모드: 원본, 관리형, 사용자 지정",
    ),
    "autonomousGuidePackagesBody": MessageLookupByLibrary.simpleMessage(
      "무엇: 매개변수를 채워 쓰는 공유 가능한 규칙 묶음입니다. 기본: 설치해도 자동 활성화되지 않습니다. 방법: YAML을 가져와 미리보기를 보고 매개변수를 채운 뒤 켜세요. 효과: 앞/뒤/교체가 병합 위치를 정하고 교체와 고위험은 다시 묻습니다. 문제: 내보내기에 매개변수 값은 담기지 않습니다.",
    ),
    "autonomousGuidePackagesTitle": MessageLookupByLibrary.simpleMessage(
      "오버라이드 패키지",
    ),
    "autonomousGuidePriorityBody": MessageLookupByLibrary.simpleMessage(
      "무엇: 내 규칙이 먼저 이깁니다(이 프로필, 그다음 전역), 그다음 선택한 모드, 마지막으로 구독 폴백입니다.\n기본값: 프로필은 자체 모드를 설정하기 전까지 전역 기본값을 따릅니다.\n방법: 전역 규칙은 전역 페이지에서 편집합니다. 프로필 페이지에서는 읽기 전용으로 표시됩니다.\n영향: 규칙은 사용자 지정 모드에서만 실행됩니다. 다른 모드에서는 휴면 상태로 남고 삭제되지 않습니다.\n문제 해결: 무시되는 것처럼 보이는 규칙은 대개 휴면 중입니다. 유효한 모드를 확인하세요.",
    ),
    "autonomousGuidePriorityTitle": MessageLookupByLibrary.simpleMessage(
      "우선순위와 상속",
    ),
    "autonomousGuideRulesBody": MessageLookupByLibrary.simpleMessage(
      "무엇: 각 규칙은 무언가(도메인, IP, 프로세스, 포트)와 일치하고 이를 대상으로 보냅니다: DIRECT, REJECT, 또는 이 프로필에 실제로 존재하는 프록시 그룹입니다.\n기본값: 새 규칙은 찾으면 프로필의 주 프록시 그룹을, 없으면 DIRECT를 대상으로 합니다.\n방법: 규칙을 추가, 편집, 순서 변경하거나 끌 수 있습니다. 순서가 우선순위입니다.\n영향: 활성화된 규칙은 구독 규칙보다 앞에 놓입니다.\n문제 해결: 존재하지 않는 대상 그룹은 트래픽을 운반할 수 없습니다. 제안된 그룹에서 고르세요.",
    ),
    "autonomousGuideRulesTitle": MessageLookupByLibrary.simpleMessage(
      "당신의 규칙과 이동 대상",
    ),
    "autonomousGuideSceneBody": MessageLookupByLibrary.simpleMessage(
      "무엇: Wi-Fi 이름이나 셀룰러 상태가 맞으면 그룹 전환, 연결, 연결 해제를 합니다. 기본: 꺼짐이며 켜기 전에는 아무것도 읽지 않습니다. 방법: 장면을 추가하고 요청 시 Wi-Fi 권한을 허용하세요. 효과: 처음 맞는 장면이 적용되고 SSID는 기기에만 남으며 로그는 가려집니다. 문제: 권한이 없으면 읽을 수 없다고 표시하고 추측하지 않습니다.",
    ),
    "autonomousGuideSceneTitle": MessageLookupByLibrary.simpleMessage(
      "SSID 장면",
    ),
    "autonomousGuideSubscriptionBody": MessageLookupByLibrary.simpleMessage(
      "무엇: 구독 규칙을 전체, 프로필별, 개별적으로 끕니다. 기본: 모두 켜짐. 방법: 스위치만 쓰세요. 구독 원문은 바뀌지 않습니다. 효과: 끈 규칙은 실행되지 않습니다. 문제: 잘못 끄면 트래픽이 잘못된 길로 갑니다.",
    ),
    "autonomousGuideSubscriptionTitle": MessageLookupByLibrary.simpleMessage(
      "구독 규칙 스위치",
    ),
    "autonomousGuideTitle": MessageLookupByLibrary.simpleMessage("자율 라우팅 가이드"),
    "autonomousGuideToolsBody": MessageLookupByLibrary.simpleMessage(
      "무엇: 가져오기는 먼저 미리보기를 보여줍니다 — 추가될 것, 중복, 인식할 수 없는 줄 — 확인 후에만 씁니다. \'일치 테스트\'는 내 규칙 층만 판단하고 판단할 수 없는 것을 명시합니다.\n기본값: 확인 없이는 아무것도 쓰이지 않습니다.\n방법: 내보내기는 규칙을 JSON으로 복사합니다. 모든 변경은 기록에 남습니다.\n영향: 원본 복원은 여기의 내 규칙을 지우고 적힌 그대로로 돌아갑니다.\n문제 해결: 복원은 변경 기록에서 되돌릴 수 있습니다.",
    ),
    "autonomousGuideToolsTitle": MessageLookupByLibrary.simpleMessage(
      "가져오기, 테스트, 기록, 복원",
    ),
    "autonomousHistory": MessageLookupByLibrary.simpleMessage("변경 기록"),
    "autonomousImport": MessageLookupByLibrary.simpleMessage("규칙 가져오기"),
    "autonomousImportConfirm": MessageLookupByLibrary.simpleMessage(
      "이 규칙 가져오기",
    ),
    "autonomousImportDuplicates": m3,
    "autonomousImportHint": MessageLookupByLibrary.simpleMessage(
      "규칙 줄, YAML 목록 또는 내보낸 JSON을 붙여넣으세요",
    ),
    "autonomousImportPreviewTitle": MessageLookupByLibrary.simpleMessage(
      "가져오기 미리보기",
    ),
    "autonomousImportRejected": m4,
    "autonomousImportWillAdd": m5,
    "autonomousImported": m6,
    "autonomousInboundAndroidOnly": MessageLookupByLibrary.simpleMessage(
      "앱별 인바운드 제어는 이 플랫폼에서는 Android에서만 사용할 수 있습니다.",
    ),
    "autonomousInboundDesc": MessageLookupByLibrary.simpleMessage(
      "아웃바운드 라우팅 전에 어떤 앱이 프록시에 들어올 수 있는지 정합니다。",
    ),
    "autonomousInboundListHint": MessageLookupByLibrary.simpleMessage(
      "한 줄에 하나",
    ),
    "autonomousInboundMode": MessageLookupByLibrary.simpleMessage(
      "어떤 앱이 들어가는지",
    ),
    "autonomousInboundModeAccept": MessageLookupByLibrary.simpleMessage(
      "목록만 들어감",
    ),
    "autonomousInboundModeFollow": MessageLookupByLibrary.simpleMessage(
      "앱별 설정 따르기",
    ),
    "autonomousInboundModeReject": MessageLookupByLibrary.simpleMessage(
      "목록은 들어가지 않음",
    ),
    "autonomousInboundPackageDesc": MessageLookupByLibrary.simpleMessage(
      "Android 패키지 이름, 한 줄에 하나.",
    ),
    "autonomousInboundPerAppDesc": MessageLookupByLibrary.simpleMessage(
      "앱별로 프록시 사용 또는 직접 연결을 선택합니다(Android).",
    ),
    "autonomousInboundProcessDesc": MessageLookupByLibrary.simpleMessage(
      "데스크톱에서는 프로세스 이름으로 식별합니다. 목록의 프로세스 전체가 대상이며 앱별 제어의 데스크톱 등가물입니다.",
    ),
    "autonomousInboundSection": MessageLookupByLibrary.simpleMessage(
      "인바운드 라우팅",
    ),
    "autonomousInheritedRules": MessageLookupByLibrary.simpleMessage(
      "전역에서 상속됨 (읽기 전용)",
    ),
    "autonomousInheritedRulesDesc": MessageLookupByLibrary.simpleMessage(
      "사용자 지정 모드에서는 전역 규칙이 이 프로필 규칙 뒤에 적용됩니다. 전역 페이지에서 수정하세요.",
    ),
    "autonomousLeakFound": m7,
    "autonomousLeakReminder": MessageLookupByLibrary.simpleMessage("직접 트래픽 알림"),
    "autonomousLeakReminderDesc": MessageLookupByLibrary.simpleMessage(
      "해외 트래픽이 직접 갈 수 있을 때만 알립니다. 자동으로 고치지 않습니다",
    ),
    "autonomousLegacyManagedOptionsDesc": MessageLookupByLibrary.simpleMessage(
      "관리 라우팅이 사용하는 프리셋과 대상.",
    ),
    "autonomousLegacyNoProfile": MessageLookupByLibrary.simpleMessage(
      "프로필의 자율 라우팅을 열면 해당 오버라이드 규칙을 편집할 수 있습니다.",
    ),
    "autonomousLegacyOverrideDesc": MessageLookupByLibrary.simpleMessage(
      "기존 오버라이드 규칙과 관리 옵션은 이제 별도 시스템이 아니라 자율 라우팅 안에 모였습니다.",
    ),
    "autonomousLegacyOverrideRulesDesc": MessageLookupByLibrary.simpleMessage(
      "이 프로필의 오버라이드 규칙 편집(기존 오버라이드 페이지).",
    ),
    "autonomousLegacyOverrideTitle": MessageLookupByLibrary.simpleMessage(
      "오버라이드 및 관리 옵션",
    ),
    "autonomousManagedDesc": MessageLookupByLibrary.simpleMessage(
      "중국은 직접, 나머지는 프록시. 켜기 전에 미리 봅니다",
    ),
    "autonomousModeSection": MessageLookupByLibrary.simpleMessage("라우팅 모드"),
    "autonomousMoreSettings": MessageLookupByLibrary.simpleMessage("추가 라우팅 설정"),
    "autonomousMoreSettingsDesc": MessageLookupByLibrary.simpleMessage(
      "그룹, 패키지, 구독 규칙, 장면, 인바운드 앱。",
    ),
    "autonomousMoveDown": MessageLookupByLibrary.simpleMessage("아래로 이동"),
    "autonomousMoveUp": MessageLookupByLibrary.simpleMessage("위로 이동"),
    "autonomousMyRules": MessageLookupByLibrary.simpleMessage("내 규칙"),
    "autonomousNoGroupsHint": MessageLookupByLibrary.simpleMessage(
      "이 프로필에서 프록시 그룹을 아직 찾지 못했습니다. DIRECT와 REJECT는 사용할 수 있습니다.",
    ),
    "autonomousNoRules": MessageLookupByLibrary.simpleMessage(
      "아직 당신의 규칙이 없습니다",
    ),
    "autonomousOriginal": MessageLookupByLibrary.simpleMessage("원본 그대로 사용"),
    "autonomousOriginalDesc": MessageLookupByLibrary.simpleMessage(
      "구독을 적힌 그대로 실행합니다. 라우팅을 다시 쓰지 않습니다",
    ),
    "autonomousOutboundDesc": MessageLookupByLibrary.simpleMessage(
      "들어온 트래픽이 어디로 갈지 정합니다: 모드, 내 규칙, 구독 규칙, 장면。",
    ),
    "autonomousOutboundSection": MessageLookupByLibrary.simpleMessage(
      "아웃바운드 라우팅",
    ),
    "autonomousOverridePackages": MessageLookupByLibrary.simpleMessage(
      "오버라이드 패키지",
    ),
    "autonomousOverridePackagesDesc": MessageLookupByLibrary.simpleMessage(
      "패키지는 라우팅 그룹 묶음에 채울 설정 몇 개를 더한 것입니다.",
    ),
    "autonomousPackageChanges": MessageLookupByLibrary.simpleMessage("바뀌는 것"),
    "autonomousPackageEmpty": MessageLookupByLibrary.simpleMessage(
      "아직 패키지가 없습니다. 가져와서 시작하세요.",
    ),
    "autonomousPackageExport": MessageLookupByLibrary.simpleMessage(
      "YAML로 내보내기",
    ),
    "autonomousPackageGlobal": MessageLookupByLibrary.simpleMessage(
      "모든 프로필에서 사용",
    ),
    "autonomousPackageGroupsCount": m8,
    "autonomousPackageHighRiskConfirm": MessageLookupByLibrary.simpleMessage(
      "이 패키지는 스크립트 또는 MITM을 선언합니다. 여기서는 실행되지 않지만 활성화할까요?",
    ),
    "autonomousPackageImport": MessageLookupByLibrary.simpleMessage("패키지 가져오기"),
    "autonomousPackageImportHint": MessageLookupByLibrary.simpleMessage(
      "패키지 YAML을 여기에 붙여넣기",
    ),
    "autonomousPackageInstall": MessageLookupByLibrary.simpleMessage(
      "설치하고 활성화",
    ),
    "autonomousPackageInstallOnly": MessageLookupByLibrary.simpleMessage(
      "설치만 하고 활성화하지 않음",
    ),
    "autonomousPackageInstalled": MessageLookupByLibrary.simpleMessage(
      "패키지를 설치했습니다",
    ),
    "autonomousPackageInvalid": MessageLookupByLibrary.simpleMessage(
      "해당 YAML을 패키지로 읽을 수 없습니다. 이름과 그룹을 확인하세요.",
    ),
    "autonomousPackageManagedPreset": MessageLookupByLibrary.simpleMessage(
      "관리 라우팅 프리셋",
    ),
    "autonomousPackageMergeAppend": MessageLookupByLibrary.simpleMessage(
      "내 규칙 뒤에 적용",
    ),
    "autonomousPackageMergePosition": MessageLookupByLibrary.simpleMessage(
      "적용 위치",
    ),
    "autonomousPackageMergePrepend": MessageLookupByLibrary.simpleMessage(
      "내 규칙보다 먼저 적용",
    ),
    "autonomousPackageMergeReplace": MessageLookupByLibrary.simpleMessage(
      "구독 규칙 대체",
    ),
    "autonomousPackageNoPermissions": MessageLookupByLibrary.simpleMessage(
      "없음",
    ),
    "autonomousPackageParamMissing": MessageLookupByLibrary.simpleMessage(
      "필수 설정을 먼저 채우세요.",
    ),
    "autonomousPackageParams": MessageLookupByLibrary.simpleMessage("설정"),
    "autonomousPackagePermissions": MessageLookupByLibrary.simpleMessage(
      "요청하는 권한",
    ),
    "autonomousPackagePreview": MessageLookupByLibrary.simpleMessage(
      "가져오기 미리보기",
    ),
    "autonomousPackagePreviewDesc": MessageLookupByLibrary.simpleMessage(
      "설치 전에 무엇이 바뀌는지 확인하세요.",
    ),
    "autonomousPackageProfile": MessageLookupByLibrary.simpleMessage(
      "이 프로필에서 사용",
    ),
    "autonomousPackageReplaceConfirm": MessageLookupByLibrary.simpleMessage(
      "이 패키지는 모든 구독 규칙을 대체합니다. 활성화할까요?",
    ),
    "autonomousPackageRequired": MessageLookupByLibrary.simpleMessage("필수"),
    "autonomousPackageVersion": m9,
    "autonomousPerProfile": MessageLookupByLibrary.simpleMessage("이 프로필"),
    "autonomousPresetGroups": MessageLookupByLibrary.simpleMessage("프리셋 그룹"),
    "autonomousPresetGroupsDesc": MessageLookupByLibrary.simpleMessage(
      "프리셋마다 따로 켜고 끌 수 있습니다.",
    ),
    "autonomousPreviewAdjust": MessageLookupByLibrary.simpleMessage(
      "조정됨 (해외 직접 -> 프록시)",
    ),
    "autonomousPreviewConfirm": MessageLookupByLibrary.simpleMessage(
      "관리형 라우팅 켜기",
    ),
    "autonomousPreviewTitle": MessageLookupByLibrary.simpleMessage(
      "관리형 라우팅 켜기 전 미리보기",
    ),
    "autonomousPreviewUncertain": MessageLookupByLibrary.simpleMessage(
      "여기서는 확인 불가 (조정될 수 있음)",
    ),
    "autonomousPreviewUntouched": MessageLookupByLibrary.simpleMessage(
      "그대로 (중국 직접, 수동 선택, 노드)",
    ),
    "autonomousPriority": MessageLookupByLibrary.simpleMessage(
      "우선순위: 당신의 규칙 > 선택한 모드 > 폴백",
    ),
    "autonomousProbe": MessageLookupByLibrary.simpleMessage("일치 테스트"),
    "autonomousProbeHint": MessageLookupByLibrary.simpleMessage(
      "도메인, IP, 프로세스 또는 포트를 입력하세요",
    ),
    "autonomousProbeLayerNote": MessageLookupByLibrary.simpleMessage(
      "여기서는 사용자 규칙 단계만 판정합니다. 관리형·구독 단계는 판정하지 않습니다.",
    ),
    "autonomousProbeMatched": m10,
    "autonomousProbeNoMatch": MessageLookupByLibrary.simpleMessage(
      "사용자 규칙과 일치하지 않습니다. 선택한 모드와 구독이 결정합니다",
    ),
    "autonomousProbeUndecidable": m11,
    "autonomousProbeUndecidedLayer": MessageLookupByLibrary.simpleMessage(
      "이 단계에서는 판정 불가 (커널 데이터 필요):",
    ),
    "autonomousQuestionGlobal": MessageLookupByLibrary.simpleMessage(
      "전역 기본값은 어떻게 라우팅할까요?",
    ),
    "autonomousQuestionProfile": MessageLookupByLibrary.simpleMessage(
      "이 프로필은 어떻게 라우팅할까요?",
    ),
    "autonomousRestoreOriginal": MessageLookupByLibrary.simpleMessage(
      "원본으로 복원",
    ),
    "autonomousRestoreOriginalDesc": m12,
    "autonomousRouting": MessageLookupByLibrary.simpleMessage("자율 라우팅"),
    "autonomousRoutingDesc": MessageLookupByLibrary.simpleMessage(
      "당신의 구독, 당신의 결정. 원본 모드는 아무것도 바꾸지 않고, 관리형과 사용자 지정은 당신 스스로의 선택입니다.",
    ),
    "autonomousRuleInvalid": MessageLookupByLibrary.simpleMessage(
      "규칙이 불완전하거나 형식이 잘못되었습니다",
    ),
    "autonomousRuleNote": MessageLookupByLibrary.simpleMessage("메모"),
    "autonomousRuleOptions": MessageLookupByLibrary.simpleMessage(
      "옵션 (예: no-resolve)",
    ),
    "autonomousRuleTarget": MessageLookupByLibrary.simpleMessage("이동 대상"),
    "autonomousRuleType": MessageLookupByLibrary.simpleMessage("유형"),
    "autonomousRuleValue": MessageLookupByLibrary.simpleMessage("일치 값"),
    "autonomousRulesDormant": MessageLookupByLibrary.simpleMessage(
      "이 규칙들은 휴면 상태입니다. 사용자 지정 모드에서만 실행되며 삭제되지 않습니다.",
    ),
    "autonomousRulesNotApplied": m13,
    "autonomousSceneActionConnect": MessageLookupByLibrary.simpleMessage("연결"),
    "autonomousSceneActionDirect": MessageLookupByLibrary.simpleMessage(
      "직접 연결",
    ),
    "autonomousSceneActionDisconnect": MessageLookupByLibrary.simpleMessage(
      "연결 해제",
    ),
    "autonomousSceneActionKeep": MessageLookupByLibrary.simpleMessage(
      "현재 라우팅 유지",
    ),
    "autonomousSceneActionProxy": MessageLookupByLibrary.simpleMessage("프록시"),
    "autonomousSceneActionReject": MessageLookupByLibrary.simpleMessage("차단"),
    "autonomousSceneActionSwitchGroup": MessageLookupByLibrary.simpleMessage(
      "그룹 전환",
    ),
    "autonomousSceneAdd": MessageLookupByLibrary.simpleMessage("장면 추가"),
    "autonomousSceneCellular": MessageLookupByLibrary.simpleMessage("셀룰러"),
    "autonomousSceneCellularAction": MessageLookupByLibrary.simpleMessage(
      "셀룰러에서",
    ),
    "autonomousSceneCurrentNetwork": MessageLookupByLibrary.simpleMessage(
      "현재 네트워크",
    ),
    "autonomousSceneDesc": MessageLookupByLibrary.simpleMessage(
      "현재 Wi-Fi 이름이나 셀룰러 네트워크에 따라 라우팅을 전환합니다.",
    ),
    "autonomousSceneEdit": MessageLookupByLibrary.simpleMessage("장면 편집"),
    "autonomousSceneEmpty": MessageLookupByLibrary.simpleMessage(
      "아직 장면이 없습니다. 추가하면 Wi-Fi 이름으로 라우팅을 전환할 수 있습니다.",
    ),
    "autonomousSceneEnable": MessageLookupByLibrary.simpleMessage(
      "Wi-Fi 장면 활성화",
    ),
    "autonomousSceneEnableDesc": MessageLookupByLibrary.simpleMessage(
      "기본값은 꺼짐입니다. 켜고 장면을 추가하기 전에는 아무것도 전환되지 않습니다.",
    ),
    "autonomousSceneExcludeSsids": MessageLookupByLibrary.simpleMessage(
      "제외할 Wi-Fi 이름",
    ),
    "autonomousSceneInvalid": MessageLookupByLibrary.simpleMessage(
      "장면 이름과 Wi-Fi 이름을 최소 하나 입력하세요.",
    ),
    "autonomousSceneName": MessageLookupByLibrary.simpleMessage("장면 이름"),
    "autonomousSceneOffline": MessageLookupByLibrary.simpleMessage(
      "오프라인/알 수 없음",
    ),
    "autonomousSceneOnCellular": MessageLookupByLibrary.simpleMessage(
      "셀룰러에서도 일치",
    ),
    "autonomousScenePermission": MessageLookupByLibrary.simpleMessage(
      "현재 Wi-Fi 이름을 읽으려면 많은 시스템에서 위치/Wi-Fi 권한이 필요합니다. 거부하면 장면이 전환되지 않을 뿐입니다.",
    ),
    "autonomousScenePermissionDenied": MessageLookupByLibrary.simpleMessage(
      "Wi-Fi 이름을 읽을 수 없습니다(권한 거부 또는 사용 불가). Wi-Fi 장면은 전환되지 않으며 셀룰러 장면은 동작합니다.",
    ),
    "autonomousScenePlatformNote": MessageLookupByLibrary.simpleMessage(
      "플랫폼 차이: Android와 iOS는 Wi-Fi 이름을 위치 권한 뒤에 둡니다. 데스크톱에서는 제공되지 않을 수 있습니다. 이름을 읽을 수 없으면 라우팅은 그대로 유지됩니다.",
    ),
    "autonomousSceneRequestPermission": MessageLookupByLibrary.simpleMessage(
      "Wi-Fi 이름 읽기 허용",
    ),
    "autonomousSceneSsidHint": MessageLookupByLibrary.simpleMessage("한 줄에 하나씩"),
    "autonomousSceneSsids": MessageLookupByLibrary.simpleMessage(
      "Wi-Fi 이름(SSID)",
    ),
    "autonomousSceneTargetGroup": MessageLookupByLibrary.simpleMessage(
      "전환할 그룹",
    ),
    "autonomousSceneTargetMember": MessageLookupByLibrary.simpleMessage(
      "선택할 멤버(선택)",
    ),
    "autonomousSceneTitle": MessageLookupByLibrary.simpleMessage(
      "Wi-Fi 장면(SSID)",
    ),
    "autonomousSceneWifi": MessageLookupByLibrary.simpleMessage("Wi-Fi 네트워크"),
    "autonomousSceneWifiAction": MessageLookupByLibrary.simpleMessage(
      "일치하는 Wi-Fi에서",
    ),
    "autonomousSearchDesc": MessageLookupByLibrary.simpleMessage(
      "관리형 라우팅, 사용자 규칙 또는 원본 구독 그대로 — 선택은 당신 몫",
    ),
    "autonomousSelectedEffectiveHint": MessageLookupByLibrary.simpleMessage(
      "선택하면 바로 적용됩니다. 저장할 필요가 없습니다.",
    ),
    "autonomousSubscriptionRuleDisabled": MessageLookupByLibrary.simpleMessage(
      "사용자가 비활성화함",
    ),
    "autonomousSubscriptionRules": MessageLookupByLibrary.simpleMessage(
      "구독 규칙",
    ),
    "autonomousSubscriptionRulesCount": m14,
    "autonomousSubscriptionRulesDesc": MessageLookupByLibrary.simpleMessage(
      "구독 자체 규칙이며 여기서는 읽기 전용입니다. 전체 또는 개별적으로 끌 수 있습니다.",
    ),
    "autonomousSubscriptionRulesEmpty": MessageLookupByLibrary.simpleMessage(
      "이 프로필의 구독 규칙을 아직 읽지 못했습니다.",
    ),
    "autonomousSubscriptionRulesEnable": MessageLookupByLibrary.simpleMessage(
      "이 프로필에서 구독 규칙 사용",
    ),
    "autonomousSubscriptionRulesEnableDesc":
        MessageLookupByLibrary.simpleMessage(
          "끄면 이 프로필은 구독 규칙을 건너뜁니다. 내 규칙은 그대로 적용됩니다.",
        ),
    "autonomousSubscriptionRulesErrorHint":
        MessageLookupByLibrary.simpleMessage(
          "트래픽을 확실히 잘못 보내는 규칙만 개별적으로 끄세요. 확실하지 않으면 켜 두세요.",
        ),
    "autonomousSubscriptionRulesGlobalDisable":
        MessageLookupByLibrary.simpleMessage("구독 규칙 전역 비활성화"),
    "autonomousSubscriptionRulesGlobalDisableDesc":
        MessageLookupByLibrary.simpleMessage(
          "켜면 각 프로필 설정과 관계없이 모든 프로필이 구독 규칙을 건너뜁니다.",
        ),
    "autonomousSubscriptionRulesReadOnly": MessageLookupByLibrary.simpleMessage(
      "구독 원문은 절대 수정되지 않습니다. 비활성화는 되돌릴 수 있는 로컬 층일 뿐입니다.",
    ),
    "autonomousToolsCategory": MessageLookupByLibrary.simpleMessage("도구"),
    "autonomousToolsCategoryDesc": MessageLookupByLibrary.simpleMessage(
      "대상을 테스트하고, 변경 기록을 보고, 규칙을 가져오거나 내보냅니다.",
    ),
    "autonomousUndo": MessageLookupByLibrary.simpleMessage("이 전으로 되돌리기"),
    "back": MessageLookupByLibrary.simpleMessage("뒤로"),
    "backgroundWatermark": MessageLookupByLibrary.simpleMessage("배경 워터마크"),
    "backgroundWatermarkDesc": MessageLookupByLibrary.simpleMessage(
      "각 스테이션 페이지 오른쪽 아래에 수호자 라인 아트 워터마크를 표시합니다.",
    ),
    "backup": MessageLookupByLibrary.simpleMessage("백업"),
    "backupAndRecovery": MessageLookupByLibrary.simpleMessage("백업 및 복구"),
    "backupAndRecoveryDesc": MessageLookupByLibrary.simpleMessage(
      "WebDAV 또는 로컬로 데이터 동기화",
    ),
    "backupEnableAnyway": MessageLookupByLibrary.simpleMessage("그래도 활성화"),
    "backupEncryptedTip": MessageLookupByLibrary.simpleMessage(
      "AES-256으로 백업을 암호화했습니다",
    ),
    "backupExportAnyway": MessageLookupByLibrary.simpleMessage("그래도 내보내기"),
    "backupPassword": MessageLookupByLibrary.simpleMessage("백업 비밀번호"),
    "backupPasswordDesc": MessageLookupByLibrary.simpleMessage(
      "AES-256 암호화, 비우면 없음",
    ),
    "backupPasswordRequired": MessageLookupByLibrary.simpleMessage(
      "이 백업은 암호화되어 있습니다. 비밀번호를 입력하세요",
    ),
    "backupPasswordTip": MessageLookupByLibrary.simpleMessage(
      "12자 이상；영문자, 숫자, 기호만 지원됩니다",
    ),
    "backupPasswordTooShort": MessageLookupByLibrary.simpleMessage(
      "백업 비밀번호는 12자 이상으로 설정하세요. 비워 두면 암호화되지 않습니다.",
    ),
    "backupPasswordWrong": MessageLookupByLibrary.simpleMessage(
      "백업 비밀번호가 올바르지 않습니다. 비밀번호를 확인한 뒤 다시 시도하세요. 백업을 만들 때 설정한 비밀번호가 없으면 복원할 수 없습니다.",
    ),
    "backupSuccess": MessageLookupByLibrary.simpleMessage("백업 성공"),
    "backupUnencryptedLocalWarning": MessageLookupByLibrary.simpleMessage(
      "백업 비밀번호가 설정되어 있지 않아 이 백업 파일은 암호화되지 않습니다. 백업에는 구독 주소와 계정 자격 정보가 포함되어 있어 파일을 읽을 수 있는 사람은 누구나 이를 읽을 수 있습니다. 파일이 이 기기를 벗어날 수 있거나 완전히 신뢰할 수 없는 곳에 저장될 수 있다면 취소하고 먼저 백업 비밀번호를 설정하세요.",
    ),
    "backupUnencryptedTip": MessageLookupByLibrary.simpleMessage(
      "이 백업은 암호화되지 않았습니다(백업 비밀번호 미설정)",
    ),
    "backupUnencryptedTitle": MessageLookupByLibrary.simpleMessage(
      "암호화되지 않은 백업",
    ),
    "backupUnencryptedWarning": MessageLookupByLibrary.simpleMessage(
      "백업 비밀번호가 설정되어 있지 않아 이 백업은 암호화 없이 전송됩니다. 백업에는 구독 URL과 계정 자격 정보가 포함되어 있어, 서버의 파일을 읽을 수 있는 사람은 누구나 이를 읽을 수 있습니다. 저장소를 완전히 신뢰할 수 없다면 취소하고 먼저 백업 비밀번호를 설정하세요.",
    ),
    "backupUploadAnyway": MessageLookupByLibrary.simpleMessage("그래도 업로드"),
    "basicConfig": MessageLookupByLibrary.simpleMessage("코어 설정"),
    "basicConfigDesc": MessageLookupByLibrary.simpleMessage("글로벌 코어 설정 변경"),
    "batteryOptimization": MessageLookupByLibrary.simpleMessage("배터리 최적화"),
    "batteryOptimizationDesc": MessageLookupByLibrary.simpleMessage(
      "배터리 최적화 예외 권한 요청",
    ),
    "bind": MessageLookupByLibrary.simpleMessage("연결"),
    "blacklist": MessageLookupByLibrary.simpleMessage("블랙리스트"),
    "blacklistMode": MessageLookupByLibrary.simpleMessage("블랙리스트 모드"),
    "blockComment": MessageLookupByLibrary.simpleMessage("주석"),
    "blockConnection": MessageLookupByLibrary.simpleMessage("연결 차단"),
    "bpf2socksGuideNotes": MessageLookupByLibrary.simpleMessage(
      "프록시를 중지하면 BPF 프로그램이 분리되고, 비정상 종료 후 남은 흔적은 와치독이 정리합니다. 코어 자체 트래픽은 다른 루트 모드와 마찬가지로 마크로 건너뜁니다. 이 모드와 VPN 모드는 절대 함께 실행되지 않습니다.",
    ),
    "bpf2socksGuidePrereq": MessageLookupByLibrary.simpleMessage(
      "이 앱에 슈퍼유저 권한을 부여한 루팅된 기기와 eBPF가 활성화된 커널이 필요합니다(eBPF가 없으면 모드 선택 화면에서 이 모드가 회색으로 표시되고 이유가 안내됩니다).",
    ),
    "bpf2socksGuideScenes": MessageLookupByLibrary.simpleMessage(
      "가장 간결한 캡처 경로입니다. 인터페이스의 eBPF 프로그램이 트래픽을 코어 SOCKS5 포트로 직접 전달하며, TUN 기기도 iptables 체인도 사용하지 않습니다. 지원하는 커널에서 오버헤드를 가장 낮추고 싶을 때 선택하세요.",
    ),
    "bpf2socksGuideSteps": MessageLookupByLibrary.simpleMessage(
      "1. 설정을 열고 실행 모드를 BPF2SOCKS (Root)로 설정합니다.\n2. 돌아가서 평소처럼 프록시를 시작하고, 슈퍼유저 승인 창이 뜨면 허용합니다.\n3. 다른 모드로 바꾸려면 먼저 프록시를 중지한 뒤 다른 모드를 선택하고 다시 시작합니다.",
    ),
    "bpf2socksGuideTroubles": MessageLookupByLibrary.simpleMessage(
      "옵션이 회색으로 표시됨: 커널이 eBPF를 제공하지 않습니다. 대신 TPROXY나 TUN (Root)을 사용하세요. 앱 쪽에서 고칠 수 있는 문제가 아닙니다.\n시작 시 로더 실패: 앱 로그를 확인하세요. 일부 제조사 커널은 루트 권한이 있어도 BPF 로딩을 제한합니다.\n특정 인터페이스의 트래픽이 캡처되지 않음: 테더링 인터페이스는 생겼다 사라졌다 합니다. 와치독이 변경 시 다시 연결합니다. 와치독을 꺼 두었다면 설정을 전환하세요.",
    ),
    "builtIn": MessageLookupByLibrary.simpleMessage("내장"),
    "builtInManagedMode": MessageLookupByLibrary.simpleMessage("내장 모드"),
    "builtInScript": MessageLookupByLibrary.simpleMessage("내장 스크립트"),
    "bundleAddUrl": MessageLookupByLibrary.simpleMessage("구독 링크"),
    "bundleAddUrlDesc": MessageLookupByLibrary.simpleMessage(
      "새 구독으로 가져와 구성원에 추가",
    ),
    "bundleCheckFailed": MessageLookupByLibrary.simpleMessage("번들 검사에 실패했습니다"),
    "bundleCollapse": MessageLookupByLibrary.simpleMessage("구성원 접기"),
    "bundleCollapseDesc": MessageLookupByLibrary.simpleMessage(
      "활성화하면 목록에 병합된 구독 정보만 표시되며, 카드 오른쪽 아래를 탭하여 펼치거나 접을 수 있습니다",
    ),
    "bundleDedupTip": MessageLookupByLibrary.simpleMessage(
      "내용이 같은 노드는 하나만 남기며 앞선 구성원이 우선입니다",
    ),
    "bundleDroppedDesc": m15,
    "bundleExpand": MessageLookupByLibrary.simpleMessage("펼치기"),
    "bundleFailures": m16,
    "bundleMemberFailed": m17,
    "bundleMemberLimit": m18,
    "bundleMembers": MessageLookupByLibrary.simpleMessage("구성원"),
    "bundleMembersDesc": MessageLookupByLibrary.simpleMessage(
      "탭하여 노드 접두사 변경, 드래그하여 순서 변경",
    ),
    "bundleNoMembers": MessageLookupByLibrary.simpleMessage("구성원을 하나 이상 추가하세요"),
    "bundlePendingImport": MessageLookupByLibrary.simpleMessage("가져오기 대기"),
    "bundleProxies": m19,
    "bundleReportDesc": m20,
    "bundleSummary": m21,
    "bundleVerified": MessageLookupByLibrary.simpleMessage("번들 검증됨"),
    "bundledRuleSetsRestored": MessageLookupByLibrary.simpleMessage(
      "일부 번들 규칙 파일이 서명된 번들과 일치하지 않았습니다(파일 내용이 번들 안의 검증된 사본과 달랐으며, 파일 손상이나 변조 때문일 수 있습니다). 그래서 번들에서 복원되었고, 검증되지 않은 사본은 사용되지 않았습니다. 아무 조치도 필요 없습니다. 이 보호는 자동으로 작동합니다. 반복해서 발생하면 공식 릴리스에서 앱을 다시 설치하세요.",
    ),
    "bypassDomain": MessageLookupByLibrary.simpleMessage("우회 도메인"),
    "bypassDomainDesc": MessageLookupByLibrary.simpleMessage(
      "시스템 프록시 활성화 시에만 적용",
    ),
    "bypassDomainEmptyDesc": MessageLookupByLibrary.simpleMessage(
      "우회 도메인이 없습니다. 해당 호스트는 시스템 프록시를 거칩니다. 아래에서 기본값을 복원하거나 + 로 직접 추가하세요.",
    ),
    "bypassDomainGuideBody": MessageLookupByLibrary.simpleMessage(
      "여기에 있는 호스트는 시스템 프록시를 거치지 않고 직접 연결합니다(시스템 프록시 활성화 시에만 적용). 기본값에는 localhost와 사설 LAN 범위가 포함되어 로컬 서비스를 쓸 수 있습니다. * 는 와일드카드입니다(예: *.example.com). 비운 상태는 존중되며 자동으로 채워지지 않습니다. 필요하면 「기본값 복원」을 누르세요.",
    ),
    "bypassPrivateRoute": MessageLookupByLibrary.simpleMessage("사설 네트워크 우회"),
    "bypassPrivateRouteDesc": MessageLookupByLibrary.simpleMessage(
      "사설 네트워크 IP 주소 자동 우회",
    ),
    "cacheAlgorithm": MessageLookupByLibrary.simpleMessage("캐시 알고리즘"),
    "cacheAlgorithmArcDesc": MessageLookupByLibrary.simpleMessage(
      "최근 항목과 자주 쓰는 항목의 균형을 맞추는 적응형 캐시.",
    ),
    "cacheAlgorithmLruDesc": MessageLookupByLibrary.simpleMessage(
      "가장 오래 사용하지 않은 항목부터 제거합니다.",
    ),
    "cacheCorrupt": MessageLookupByLibrary.simpleMessage(
      "캐시가 손상되었습니다. 초기화하시겠습니까?",
    ),
    "cameraPermissionDenied": MessageLookupByLibrary.simpleMessage(
      "카메라 권한이 꺼져 있습니다. 시스템 설정에서 이 앱의 카메라 사용을 허용한 뒤 다시 스캔하세요.",
    ),
    "cameraPermissionDesc": MessageLookupByLibrary.simpleMessage(
      "QR 코드 스캔을 위해 카메라 권한이 필요합니다. 설정에서 권한을 허용해 주세요.",
    ),
    "cancel": MessageLookupByLibrary.simpleMessage("취소"),
    "cancelFilterSystemApp": MessageLookupByLibrary.simpleMessage(
      "시스템 앱 제외 해제",
    ),
    "cancelSelectAll": MessageLookupByLibrary.simpleMessage("전체 선택 해제"),
    "categoryAi": MessageLookupByLibrary.simpleMessage("AI"),
    "categoryAll": MessageLookupByLibrary.simpleMessage("전체"),
    "categoryChina": MessageLookupByLibrary.simpleMessage("중국 다이렉트"),
    "categoryCrypto": MessageLookupByLibrary.simpleMessage("암호화폐"),
    "categoryDeveloper": MessageLookupByLibrary.simpleMessage("개발자"),
    "categoryGaming": MessageLookupByLibrary.simpleMessage("게임 센터"),
    "categorySocial": MessageLookupByLibrary.simpleMessage("커뮤니티 플랫폼"),
    "categoryStreaming": MessageLookupByLibrary.simpleMessage("스트리밍"),
    "chainAddExit": MessageLookupByLibrary.simpleMessage("출구 추가"),
    "chainAttention": MessageLookupByLibrary.simpleMessage("체인 설정을 확인해야 합니다"),
    "chainBadge": MessageLookupByLibrary.simpleMessage("체인"),
    "chainChooseOtherProfile": MessageLookupByLibrary.simpleMessage(
      "다른 프로필 선택",
    ),
    "chainChooseTarget": MessageLookupByLibrary.simpleMessage("프록시 또는 그룹 선택"),
    "chainCoreInternal": MessageLookupByLibrary.simpleMessage("코어 내부"),
    "chainDiagnosis": MessageLookupByLibrary.simpleMessage("체인 진단"),
    "chainEnable": MessageLookupByLibrary.simpleMessage("활성화"),
    "chainEnableDesc": MessageLookupByLibrary.simpleMessage(
      "입구에서 출구까지 진짜 체인 프록시",
    ),
    "chainEntry": MessageLookupByLibrary.simpleMessage("입구"),
    "chainExit": MessageLookupByLibrary.simpleMessage("출구"),
    "chainExitProfile": MessageLookupByLibrary.simpleMessage("출구 프로필"),
    "chainExitScriptHint": MessageLookupByLibrary.simpleMessage(
      "출구 프로필에서는 스크립트를 활성화하지 마세요.",
    ),
    "chainForm": MessageLookupByLibrary.simpleMessage("체인 형태"),
    "chainFormDirect": MessageLookupByLibrary.simpleMessage("직행 (입구 → 출구)"),
    "chainFormUnsupported": MessageLookupByLibrary.simpleMessage(
      "지원하지 않음 (자체 구축 Cloudflare 계열 전방 → WireGuard/IPv6 출구)",
    ),
    "chainFormWarpRelay": MessageLookupByLibrary.simpleMessage(
      "번역 중계 (입구 → WARP중계 → 출구)",
    ),
    "chainIssueIncomplete": MessageLookupByLibrary.simpleMessage(
      "체인을 활성화하기 전에 입구와 출구를 모두 선택하세요.",
    ),
    "chainIssueOtherProfile": MessageLookupByLibrary.simpleMessage(
      "출구는 다른 프로필에서 선택하세요.",
    ),
    "chainIssueSameNode": MessageLookupByLibrary.simpleMessage(
      "입구와 출구에 같은 프록시나 그룹을 사용할 수 없습니다.",
    ),
    "chainIssueUnavailable": MessageLookupByLibrary.simpleMessage(
      "선택한 프록시, 그룹 또는 프로필을 사용할 수 없습니다. 다시 선택하세요.",
    ),
    "chainLivePaths": MessageLookupByLibrary.simpleMessage("현재 실제 경로"),
    "chainLocalDevice": MessageLookupByLibrary.simpleMessage("이 기기"),
    "chainNoActive": MessageLookupByLibrary.simpleMessage("활성 연결 없음"),
    "chainNoEntry": MessageLookupByLibrary.simpleMessage("입구 선택지가 없습니다"),
    "chainNoEntryDesc": MessageLookupByLibrary.simpleMessage(
      "현재 프로필에 사용할 수 있는 프록시나 그룹이 없습니다.",
    ),
    "chainNoExitChoices": MessageLookupByLibrary.simpleMessage("출구 선택지가 없습니다"),
    "chainNoExitChoicesDesc": MessageLookupByLibrary.simpleMessage(
      "선택한 프로필에 사용할 수 있는 프록시나 그룹이 없습니다.",
    ),
    "chainNoExits": MessageLookupByLibrary.simpleMessage(
      "이 프로필에는 사용할 수 있는 출구가 없습니다.",
    ),
    "chainNoOtherProfiles": MessageLookupByLibrary.simpleMessage(
      "다른 프로필이 없습니다",
    ),
    "chainNoOtherProfilesDesc": MessageLookupByLibrary.simpleMessage(
      "출구는 다른 프로필에서",
    ),
    "chainNoRecent": MessageLookupByLibrary.simpleMessage("아직 기록 없음"),
    "chainNotInProfile": MessageLookupByLibrary.simpleMessage(
      "이 프로필에서 찾을 수 없음",
    ),
    "chainNotInSelectedProfile": MessageLookupByLibrary.simpleMessage(
      "선택한 프로필에서 찾을 수 없음",
    ),
    "chainPath": MessageLookupByLibrary.simpleMessage("체인 경로"),
    "chainPathUnknown": MessageLookupByLibrary.simpleMessage("경로 알 수 없음"),
    "chainPublicNat64": MessageLookupByLibrary.simpleMessage(
      "공개 NAT64 게이트웨이를 통한 IPv4",
    ),
    "chainPublicNat64Desc": MessageLookupByLibrary.simpleMessage(
      "기본값은 꺼짐입니다. IPv6 전용 체인 출구에 자체 NAT64가 없을 때 이를 켜면 IPv4 목적지가 제3자 공개 NAT64 게이트웨이(nat64.net 등)를 거치지만, 경로는 끝까지 체인 출구를 통과합니다. 게이트웨이는 목적지 IPv4 주소와 출구 IPv6 주소를 볼 수 있고 로그를 남길 수 있습니다. 이것이 중요하면 꺼 둔 상태로 두세요. 그러면 IPv4 목적지에는 도달할 수 없습니다.",
    ),
    "chainRecentRecords": MessageLookupByLibrary.simpleMessage("최근 기록"),
    "chainSettingsLoadFailed": MessageLookupByLibrary.simpleMessage(
      "저장된 체인 설정을 읽을 수 없습니다(저장된 데이터가 손상되었을 수 있음). 따라서 체인 랜딩이 현재 적용되지 않았습니다. 해결 방법: 체인 설정에서 입구와 출구를 다시 선택하거나, 체인 설정을 지우고 다시 시도하세요.",
    ),
    "chainStaleEntry": MessageLookupByLibrary.simpleMessage(
      "체인 입구로 선택한 그룹 또는 노드가 현재 프로필에 더 이상 없습니다. 체인 설정에서 입구를 다시 선택하세요.",
    ),
    "chainStaleExitProfile": MessageLookupByLibrary.simpleMessage(
      "체인 출구로 선택한 프로필이 더 이상 존재하지 않습니다. 체인 설정에서 출구 프로필을 다시 선택하세요.",
    ),
    "chainStaleExitSameProfile": MessageLookupByLibrary.simpleMessage(
      "체인 출구는 다른 프로필에서 선택해야 합니다. 체인 설정에서 출구를 다시 선택하세요.",
    ),
    "chainStaleExitTarget": MessageLookupByLibrary.simpleMessage(
      "체인 출구로 선택한 그룹 또는 노드가 출구 프로필에 더 이상 없습니다. 체인 설정에서 출구를 다시 선택하세요.",
    ),
    "chainTarget": MessageLookupByLibrary.simpleMessage("대상"),
    "chainTargetGroup": MessageLookupByLibrary.simpleMessage("그룹"),
    "chainTargetProxy": MessageLookupByLibrary.simpleMessage("프록시"),
    "chainTitle": MessageLookupByLibrary.simpleMessage("체인"),
    "chainUpdatedAt": m22,
    "chainUserTraffic": MessageLookupByLibrary.simpleMessage("사용자 트래픽"),
    "chainWarnCfEntryWgUnsupported": MessageLookupByLibrary.simpleMessage(
      "지원하지 않음: 자체 구축 Cloudflare 계열 전방 + WireGuard/IPv6 출구. CF 입구는 UDP를 전달하지 않아 핸드셰이크가 통과하지 못하므로 직행으로 되돌아갔으며 연결되지 않을 수 있습니다. 공항 입구/네이티브 UDP 입구를 전방으로 쓰거나 CF 전방에는 TCP 출구를 조합하세요.",
    ),
    "chainWarnEntryTcpOnly": MessageLookupByLibrary.simpleMessage(
      "TCP 입구와 UDP가 필요한 출구라 WARP 중계를 자동으로 활성화했습니다. 입구가 자체 구축 Cloudflare 계열이면 WireGuard/IPv6 출구와의 조합은 지원하지 않습니다(CF 입구는 UDP를 전달하지 않음). 공항 입구/네이티브 UDP 입구로 바꾸거나 CF 전방에는 TCP 출구를 조합하세요.",
    ),
    "chainWarnIpv6OnlyOff": MessageLookupByLibrary.simpleMessage(
      "이 조합은 아직 동작하지 않습니다: 출구는 IPv6 전용 터널이지만 전체 IPv6 스위치가 꺼져 있어 서버 주소조차 확인할 수 없습니다. 먼저 설정에서 IPv6를 켜세요. 켜면 IPv6 트래픽은 출구를 사용하고, IPv4 트래픽은 출구 쪽 NAT64로 변환되어 체인 출구에 머뭅니다. 출구 네트워크에 NAT64가 없으면 IPv4 목적지에 도달할 수 없습니다.",
    ),
    "chainWarnWarpRelayFailed": MessageLookupByLibrary.simpleMessage(
      "WARP 중계 등록에 실패해 직행으로 되돌아갔으며 연결되지 않을 수 있습니다. 입구가 자체 구축 Cloudflare 계열이면 WireGuard/IPv6 출구와의 조합은 지원하지 않습니다(CF 입구는 UDP를 전달하지 않음). 공항 입구/네이티브 UDP 입구로 바꾸거나 CF 전방에는 TCP 출구를 조합하세요. 탭하면 수동 재시도할 수 있으며 자동 주기 재시도는 하지 않습니다.",
    ),
    "chainWarnWgNoUdp": MessageLookupByLibrary.simpleMessage(
      "이 조합은 동작하지 않습니다: 출구는 WireGuard라 진입이 UDP를 중계해야 하지만, 선택한 진입은 TCP 전용입니다(Reality, AnyTLS, ws/xhttp 전송 등). UDP를 지원하는 진입(Hysteria2, TUIC, UDP가 켜진 노드)을 선택하세요.",
    ),
    "chainWarnWgUdpUnknown": MessageLookupByLibrary.simpleMessage(
      "참고: 출구는 WireGuard라 진입이 UDP를 중계해야 합니다. 선택한 진입이 UDP를 중계하는지는 설정만으로 알 수 없습니다. 출구가 시간 초과되면 Hysteria2/TUIC 진입이나 UDP가 켜진 진입으로 전환하세요.",
    ),
    "chainWarpRelayRegisterFailed": MessageLookupByLibrary.simpleMessage(
      "WARP 중계 등록에 실패해 직행으로 되돌아갔으며 연결되지 않을 수 있습니다. 입구가 자체 구축 Cloudflare 계열이면 이 조합은 지원하지 않습니다",
    ),
    "changeRoutingModeDesc": MessageLookupByLibrary.simpleMessage(
      "글로벌 또는 직접 연결 모드에서는 시스템 명시 직접 예외(중국 직접, LAN 직접)가 일시 중지됩니다. 차단 옵션(개인정보 보호, WebRTC 차단, 광고 차단)은 새 모드에서도 계속 적용됩니다. 선택은 유지되며 규칙 모드로 돌아오면 예외가 재개됩니다.",
    ),
    "changeRoutingModeTitle": MessageLookupByLibrary.simpleMessage(
      "라우팅 모드를 변경하시겠습니까?",
    ),
    "chasingDots": MessageLookupByLibrary.simpleMessage("체이싱 도트"),
    "checkError": MessageLookupByLibrary.simpleMessage("확인 실패"),
    "checkFailed": MessageLookupByLibrary.simpleMessage(
      "검사를 완료할 수 없습니다. 네트워크나 현재 아웃바운드를 사용할 수 없을 수 있습니다. 잠시 후 다시 시도하세요.",
    ),
    "checkOrAddProfile": MessageLookupByLibrary.simpleMessage(
      "먼저 프로필을 추가해 주세요",
    ),
    "checkUpdate": MessageLookupByLibrary.simpleMessage("업데이트 확인"),
    "checkUpdateError": MessageLookupByLibrary.simpleMessage(
      "현재 최신 버전을 사용 중입니다",
    ),
    "checkUpdateFailed": MessageLookupByLibrary.simpleMessage(
      "업데이트를 확인하지 못했습니다. 네트워크 연결을 확인한 뒤 다시 시도해 주세요.",
    ),
    "checkUrlTip": MessageLookupByLibrary.simpleMessage("URL이 올바른지 확인해 주세요"),
    "checkedAgo": m23,
    "checking": MessageLookupByLibrary.simpleMessage("확인 중..."),
    "chooseFront": MessageLookupByLibrary.simpleMessage("노드 또는 그룹 선택"),
    "circle": MessageLookupByLibrary.simpleMessage("서클"),
    "clear": MessageLookupByLibrary.simpleMessage("지우기"),
    "clearCache": MessageLookupByLibrary.simpleMessage("캐시 지우기"),
    "clearCacheDesc": MessageLookupByLibrary.simpleMessage(
      "FakeIP 및 DNS 캐시를 지우시겠습니까?",
    ),
    "clearCacheTitle": MessageLookupByLibrary.simpleMessage("캐시 지우기"),
    "clearData": MessageLookupByLibrary.simpleMessage("앱 설정 지우기"),
    "clearDataDone": MessageLookupByLibrary.simpleMessage(
      "앱 설정을 지웠습니다(구독 파일은 유지)",
    ),
    "clearDataTipDesc": MessageLookupByLibrary.simpleMessage(
      "모든 앱 설정이 기본값으로 재설정됩니다. 구독, 스크립트, 노드는 유지됩니다. 계속하시겠습니까?",
    ),
    "clearDataTipTitle": MessageLookupByLibrary.simpleMessage("위험한 작업"),
    "clearDelayHistory": MessageLookupByLibrary.simpleMessage("기록 지우기"),
    "clearDelayHistoryTip": MessageLookupByLibrary.simpleMessage(
      "이 기기의 지연 기록을 모두 삭제할까요? 되돌릴 수 없습니다.",
    ),
    "clearFilter": MessageLookupByLibrary.simpleMessage("필터 지우기"),
    "clipboard": MessageLookupByLibrary.simpleMessage("클립보드"),
    "clipboardDesc": MessageLookupByLibrary.simpleMessage(
      "클립보드에서 구독 링크 자동 가져오기",
    ),
    "clipboardExport": MessageLookupByLibrary.simpleMessage("클립보드로 내보내기"),
    "clipboardImport": MessageLookupByLibrary.simpleMessage("클립보드에서 가져오기"),
    "clipboardReadFailed": MessageLookupByLibrary.simpleMessage(
      "클립보드 읽기에 실패했습니다. 아래 원본 메시지를 펼쳐 보거나 복사할 수 있습니다.",
    ),
    "close": MessageLookupByLibrary.simpleMessage("닫기"),
    "closeAll": MessageLookupByLibrary.simpleMessage("모두 닫기"),
    "cloudflareTerms": MessageLookupByLibrary.simpleMessage(
      "Cloudflare 서비스 약관",
    ),
    "coexistAttention": MessageLookupByLibrary.simpleMessage("확인 필요"),
    "coexistExitDns": MessageLookupByLibrary.simpleMessage("출구 DNS"),
    "coexistExitDnsDesc": MessageLookupByLibrary.simpleMessage(
      "출구 노드를 고르면 이름 해석도 출구를 따라 답과 출구가 일치합니다.",
    ),
    "coexistMagicDnsDesc": MessageLookupByLibrary.simpleMessage(
      "기기 이름은 테일넷 리졸버로 해석됩니다.",
    ),
    "coexistOff": MessageLookupByLibrary.simpleMessage("꺼짐 / 해당 없음"),
    "coexistOk": MessageLookupByLibrary.simpleMessage("적용 중"),
    "coexistPacBypass": MessageLookupByLibrary.simpleMessage("시스템 프록시 우회"),
    "coexistPacBypassDesc": MessageLookupByLibrary.simpleMessage(
      "그룹 네트워크가 켜져 있는 동안 그 이름(*.ts.net)과 범위(100.64.0.0/10, fd7a:115c:a1e0::/48)가 시스템 프록시 우회 목록에 자동으로 추가됩니다. 내 목록은 유지되고 끄면 원래대로 돌아옵니다.",
    ),
    "coexistTailnetRoute": MessageLookupByLibrary.simpleMessage("테일넷 경로"),
    "coexistTailnetRouteDesc": MessageLookupByLibrary.simpleMessage(
      "테일넷 주소는 내장 항목으로 가고 프록시 노드로 가지 않습니다.",
    ),
    "coexistTunExclude": MessageLookupByLibrary.simpleMessage("TUN 캡처"),
    "coexistTunExcludeDesc": MessageLookupByLibrary.simpleMessage(
      "TUN이 켜지면 테일넷 공간을 끌어와 항목으로 라우팅합니다. 꺼지면 다른 앱이 테일넷 주소에 닿지 못할 수 있습니다.",
    ),
    "coexistenceTitle": MessageLookupByLibrary.simpleMessage("공존 점검"),
    "collapse": MessageLookupByLibrary.simpleMessage("접기"),
    "color": MessageLookupByLibrary.simpleMessage("색상"),
    "colorSchemes": MessageLookupByLibrary.simpleMessage("색상 팔레트"),
    "columns": MessageLookupByLibrary.simpleMessage("열 수"),
    "compatible": MessageLookupByLibrary.simpleMessage("호환 모드"),
    "compatibleDesc": MessageLookupByLibrary.simpleMessage(
      "일부 자체 기능을 비활성화하고 완벽한 Clash 호환성 제공",
    ),
    "concurrencyLimit": MessageLookupByLibrary.simpleMessage("동시 테스트 제한"),
    "concurrencyLimitDesc": MessageLookupByLibrary.simpleMessage(
      "지연 시간 테스트 최대 동시 실행 수",
    ),
    "configProtectionFailed": MessageLookupByLibrary.simpleMessage(
      "자격 증명을 암호화하여 저장할 수 없어 구성이 저장되지 않았습니다. 이전에 저장된 구성은 변경되지 않았습니다. 시스템 보안 저장소(키체인)를 사용할 수 있는지 확인한 후 다시 시도하세요.",
    ),
    "configRollbackNotice": MessageLookupByLibrary.simpleMessage(
      "새 설정을 적용하지 못해 이전의 동작하는 설정을 유지했습니다",
    ),
    "confirm": MessageLookupByLibrary.simpleMessage("확인"),
    "congestionController": MessageLookupByLibrary.simpleMessage("혼잡 제어"),
    "connection": MessageLookupByLibrary.simpleMessage("활성 연결"),
    "connectionCloseFailed": MessageLookupByLibrary.simpleMessage(
      "연결을 닫지 못했습니다. 다시 시도하세요",
    ),
    "connections": MessageLookupByLibrary.simpleMessage("연결"),
    "connectionsActive": MessageLookupByLibrary.simpleMessage("활성"),
    "connectionsClosed": MessageLookupByLibrary.simpleMessage("종료됨"),
    "connectionsDesc": MessageLookupByLibrary.simpleMessage("활성 및 종료된 연결 보기"),
    "connectionsSort": MessageLookupByLibrary.simpleMessage("연결 정렬"),
    "connectionsSortDefaultDesc": MessageLookupByLibrary.simpleMessage(
      "새 연결이 먼저 표시됩니다.",
    ),
    "connectionsSortRealTimeSpeedDesc": MessageLookupByLibrary.simpleMessage(
      "현재 속도가 빠른 연결이 먼저 표시됩니다.",
    ),
    "connectionsSortTotalTrafficDesc": MessageLookupByLibrary.simpleMessage(
      "누적 트래픽이 많은 연결이 먼저 표시됩니다.",
    ),
    "connectivity": MessageLookupByLibrary.simpleMessage("연결 상태:"),
    "connectivityAllReachable": MessageLookupByLibrary.simpleMessage("모두 연결됨"),
    "connectivityDomesticTargets": MessageLookupByLibrary.simpleMessage(
      "국내 확인",
    ),
    "connectivityExitTargets": MessageLookupByLibrary.simpleMessage("출구 확인"),
    "connectivityFailedRemedy": MessageLookupByLibrary.simpleMessage(
      "연결할 수 없음: 네트워크와 프록시 상태를 확인하고 코어가 실행 중인지 확인한 뒤 다시 시도하세요",
    ),
    "connectivityNoneReachable": MessageLookupByLibrary.simpleMessage(
      "모두 연결 불가",
    ),
    "connectivityNotTested": MessageLookupByLibrary.simpleMessage(
      "아직 테스트하지 않음",
    ),
    "connectivityPartiallyReachable": MessageLookupByLibrary.simpleMessage(
      "일부 연결됨",
    ),
    "connectivityTest": MessageLookupByLibrary.simpleMessage("연결 테스트"),
    "connectivityTestDesc": MessageLookupByLibrary.simpleMessage(
      "현재 노드 회선이 정상인지 확인합니다",
    ),
    "connectivityTesting": MessageLookupByLibrary.simpleMessage("테스트 중…"),
    "connectivityTimeoutRemedy": MessageLookupByLibrary.simpleMessage(
      "시간 초과: 현재 출구 노드가 사용 가능한지 확인하거나 노드를 전환한 뒤 다시 시도하세요",
    ),
    "connectivityUnreachable": MessageLookupByLibrary.simpleMessage("연결 불가"),
    "contactMe": MessageLookupByLibrary.simpleMessage("문의하기"),
    "content": MessageLookupByLibrary.simpleMessage("내용"),
    "contentScheme": MessageLookupByLibrary.simpleMessage("콘텐츠 테마"),
    "continent": MessageLookupByLibrary.simpleMessage("대륙"),
    "controlSecret": MessageLookupByLibrary.simpleMessage("제어 비밀번호"),
    "controlSecretDesc": MessageLookupByLibrary.simpleMessage(
      "RESTful API 접근 비밀번호",
    ),
    "converterConverting": MessageLookupByLibrary.simpleMessage("변환 중…"),
    "converterDesc": MessageLookupByLibrary.simpleMessage(
      "이 기기에서 구독을 바로 쓸 수 있는 설정으로 변환합니다. 계정도 토큰도 중간 서버도 없습니다.",
    ),
    "converterDescShort": MessageLookupByLibrary.simpleMessage("이 기기에서 구독 변환"),
    "converterErrFetchFailed": MessageLookupByLibrary.simpleMessage(
      "구독 주소를 열 수 없습니다. 네트워크 연결과 주소를 확인한 뒤 다시 시도하세요.",
    ),
    "converterErrNoNodes": MessageLookupByLibrary.simpleMessage(
      "사용 가능한 노드를 찾지 못했습니다. 소스가 유효한 구독이고 링크가 완전한지 확인하세요.",
    ),
    "converterErrSourcesRequired": MessageLookupByLibrary.simpleMessage(
      "원본 구독 링크를 최소 하나 입력하세요.",
    ),
    "converterErrTooBig": MessageLookupByLibrary.simpleMessage(
      "구독 내용이 너무 커서 이 기기에서 변환할 수 없습니다(한도: 소스당 32MB, 총 64MB). 소스를 줄이고 다시 시도하세요.",
    ),
    "converterErrTooManyNodes": MessageLookupByLibrary.simpleMessage(
      "노드가 너무 많습니다(20,000개 초과). 소스를 나눠 따로 변환하세요.",
    ),
    "converterErrUnrecognized": MessageLookupByLibrary.simpleMessage(
      "이 내용을 구독으로 인식할 수 없습니다. 구독 링크, Clash 또는 sing-box 문서, 노드 링크를 붙여넣으세요.",
    ),
    "converterExpireLabel": MessageLookupByLibrary.simpleMessage("만료일(선택)"),
    "converterGuideChainBody": MessageLookupByLibrary.simpleMessage(
      "이전 변환기 구성은 체인 설정(입구 구독 → 출구 구독)을 서버에서 만들었습니다. 이 앱에서는 체인이 기본 기능입니다. 구독을 평소처럼 가져온 뒤 앱의 체인 설정에서 체인을 구성하세요. 착지 그룹, 입구, 출구는 거기서 선택하고 코어가 직접 적용합니다. 변환된 구독도 다른 구독과 똑같이 체인에서 동작합니다.",
    ),
    "converterGuideChainTitle": MessageLookupByLibrary.simpleMessage("체인에 대해"),
    "converterGuideDataBody": MessageLookupByLibrary.simpleMessage(
      "모든 것이 이 기기에서 일어납니다. 붙여넣은 소스, 그 노드, 변환된 설정은 기기를 떠나지 않습니다. 예외는 자신의 구독 주소를 가져오는 것뿐이며, 이는 구독 업데이트와 같은 요청입니다. 계정도 토큰도 제3자 서비스도 관여하지 않고, 구독에 관한 정보가 개발자에게 전송되지 않습니다. 가져온 구독은 업데이트 시 로컬 재변환을 위해 소스를 기기에 저장합니다. 구독을 삭제하면 소스도 함께 사라집니다.",
    ),
    "converterGuideDataTitle": MessageLookupByLibrary.simpleMessage(
      "개인정보와 데이터",
    ),
    "converterGuideErrorsBody": MessageLookupByLibrary.simpleMessage(
      "사용 가능한 노드가 없습니다. 모든 소스가 노드를 만들지 못했습니다. 링크가 불완전하거나 구독이 비었거나 만료됐거나 읽을 수 없는 형식일 수 있습니다. 브라우저에서 소스 링크를 열어 응답을 확인해 보세요.\n주소를 열 수 없습니다. 기기가 구독을 전혀 가져오지 못했습니다. 네트워크(앱은 구독 다운로드와 같은 보호 경로로 가져옵니다)와 주소 자체를 확인하세요.\n오류 페이지를 반환하는 소스는 클라이언트 식별을 바꿔 여러 번 시도한 뒤 건너뜁니다. 최소 하나의 소스에서 노드를 얻으면 변환은 성공합니다.\n변환된 설정이 앱에 거부됐습니다. 소스를 제공업체에 신고하세요. 변환기는 표준 레이아웃 설정만 내보내므로 거부는 보통 소스 자체의 형식 오류를 뜻합니다.",
    ),
    "converterGuideErrorsTitle": MessageLookupByLibrary.simpleMessage(
      "문제가 생겼을 때",
    ),
    "converterGuideImportBody": MessageLookupByLibrary.simpleMessage(
      "소스를 입력하세요. 구독 링크 또는 개별 노드 링크를 한 줄에 하나씩(| 구분도 가능). 여러 소스는 하나의 설정으로 합쳐집니다. 또는 \"기존 구독 사용\"을 눌러 앱에 이미 있는 구독에서 시작하세요. 원하면 이름을 지정하고 \"변환하여 가져오기\"를 누르세요. 지원 입력: 구독 URL(Clash YAML, sing-box JSON, base64 목록, proxy-provider 문서를 자동 감지)과 직접 노드 링크(Shadowsocks, VMess, VLESS, Trojan, Hysteria2, TUIC, AnyTLS, HTTP(S) 프록시). 변환된 설정은 표준 레이아웃입니다. 자동 선택 지역 그룹, 서비스 그룹, 규칙 세트, 자동 선택이 앞서는 기본 프록시.",
    ),
    "converterGuideImportTitle": MessageLookupByLibrary.simpleMessage(
      "변환 및 가져오기",
    ),
    "converterGuideRemovedBody": MessageLookupByLibrary.simpleMessage(
      "이전 버전에서는 변환기를 본인의 Cloudflare 계정에 원클릭으로 배포할 수 있었지만, 이 기능은 종료되었습니다. 이제 변환은 전적으로 이 기기에서 이루어지며 계정도 토큰도 필요 없고, 본인의 구독을 가져오는 것 외에는 어떤 데이터도 전송하지 않습니다. 이전 버전에서 배포한 변환기는 본인의 Cloudflare 계정에 그대로 남아 실행되지만, 이 앱은 더 이상 연결하지 않습니다. 다른 앱에서 그 주소를 계속 사용하거나, Cloudflare 대시보드(Workers & Pages → subscription-chain-converter → 설정 → 삭제)에서 삭제할 수 있습니다. 로컬 변환은 변함이 없습니다.",
    ),
    "converterGuideRemovedTitle": MessageLookupByLibrary.simpleMessage(
      "클라우드 배포(종료됨)",
    ),
    "converterGuideTitle": MessageLookupByLibrary.simpleMessage("변환기 안내"),
    "converterGuideUsageBody": MessageLookupByLibrary.simpleMessage(
      "소스 구독이 사용량을 보고하면 변환기는 모든 소스의 보고를 합산하고(만료는 가장 이른 것) 가져온 구독에 표시합니다. 세 가지 선택 항목은 보고가 없는 소스의 대체용입니다. 총 트래픽(숫자만이면 GB, 1.5TB나 500GB 같은 단위도 가능), 사용한 트래픽, 만료일(YYYY-MM-DD, 베이징 시간 그날의 끝). 소스에 사용량이 표시되지 않아 표시하고 싶은 경우가 아니면 비워 두세요.",
    ),
    "converterGuideUsageTitle": MessageLookupByLibrary.simpleMessage("트래픽과 만료"),
    "converterGuideWhatBody": MessageLookupByLibrary.simpleMessage(
      "일부 구독은 이 앱에서 쓰기 전에 변환이 필요합니다. 형식이 다르고, 노드를 그룹화해야 하며, 트래픽과 만료 정보를 가져와야 하기 때문입니다. 이 변환기는 전적으로 이 기기에서 실행됩니다. 독립 변환 서비스와 같은 변환을 로컬에서 수행합니다. 만들 계정도, 붙여넣을 토큰도, 중간 서버도 없습니다. 구독 링크를 붙여넣거나(또는 기존 구독 선택) 변환을 누르면 결과가 일반 구독으로 가져와집니다. 나중에 그 구독을 업데이트하면 변환이 이 기기에서 다시 실행되어 새 노드가 같은 그룹과 규칙으로 도착합니다.",
    ),
    "converterGuideWhatTitle": MessageLookupByLibrary.simpleMessage("이게 무엇인가요"),
    "converterImport": MessageLookupByLibrary.simpleMessage("변환 가져오기"),
    "converterImportButton": MessageLookupByLibrary.simpleMessage("변환하고 가져오기"),
    "converterImportDesc": MessageLookupByLibrary.simpleMessage(
      "구독을 로컬에서 변환해 가져오기",
    ),
    "converterImportDone": MessageLookupByLibrary.simpleMessage(
      "변환하여 구독으로 가져왔습니다.",
    ),
    "converterLocalNote": MessageLookupByLibrary.simpleMessage(
      "변환은 전적으로 이 기기에서 실행됩니다. 소스는 어디에도 업로드되지 않습니다. 네트워크 요청은 자신의 구독 주소를 가져오는 것뿐입니다.",
    ),
    "converterNameLabel": MessageLookupByLibrary.simpleMessage("구독 이름 (선택)"),
    "converterPickExisting": MessageLookupByLibrary.simpleMessage("기존 구독 사용"),
    "converterPreviewDroppedLabel": MessageLookupByLibrary.simpleMessage(
      "제외된 잘못된 노드",
    ),
    "converterPreviewFailClosedDialerLabel":
        MessageLookupByLibrary.simpleMessage("차단된 체인 노드(입구 없음)"),
    "converterPreviewGroupsLabel": MessageLookupByLibrary.simpleMessage(
      "프록시 그룹",
    ),
    "converterPreviewNodesLabel": MessageLookupByLibrary.simpleMessage("노드"),
    "converterPreviewTitle": MessageLookupByLibrary.simpleMessage("변환 결과"),
    "converterReadinessDanglingMember": MessageLookupByLibrary.simpleMessage(
      "그룹이 없는 멤버를 참조합니다",
    ),
    "converterReadinessDanglingProvider": MessageLookupByLibrary.simpleMessage(
      "규칙이 없는 규칙 집합을 참조합니다",
    ),
    "converterReadinessDanglingTarget": MessageLookupByLibrary.simpleMessage(
      "규칙이 없는 그룹을 가리킵니다",
    ),
    "converterReadinessDuplicate": MessageLookupByLibrary.simpleMessage(
      "노드 이름이 중복됩니다",
    ),
    "converterReadinessEmptyGroup": MessageLookupByLibrary.simpleMessage(
      "빈 그룹이 있습니다",
    ),
    "converterReadinessIssues": MessageLookupByLibrary.simpleMessage(
      "준비 상태 점검에서 문제가 발견되었습니다:",
    ),
    "converterReadinessMissingMatch": MessageLookupByLibrary.simpleMessage(
      "MATCH 폴백 규칙이 없습니다",
    ),
    "converterReadinessNoProxies": MessageLookupByLibrary.simpleMessage(
      "사용 가능한 노드가 없습니다",
    ),
    "converterReadinessOk": MessageLookupByLibrary.simpleMessage(
      "준비 상태 점검: 통과 — 노드, 그룹, 규칙 참조가 완전합니다.",
    ),
    "converterSourcesHint": MessageLookupByLibrary.simpleMessage(
      "구독 링크 또는 노드 링크를 한 줄에 하나씩 또는 | 로 구분 — 여러 개는 하나의 설정으로 합쳐집니다",
    ),
    "converterSourcesLabel": MessageLookupByLibrary.simpleMessage("원본 구독 링크"),
    "converterTitle": MessageLookupByLibrary.simpleMessage("구독 변환"),
    "converterTrafficLabel": MessageLookupByLibrary.simpleMessage("총 트래픽(선택)"),
    "converterUsageHint": MessageLookupByLibrary.simpleMessage(
      "소스 자체가 사용량을 보고하지 않을 때만 사용됩니다. 예: 총 1.5TB, 사용 200GB, 만료 2027-01-01.",
    ),
    "converterUsedLabel": MessageLookupByLibrary.simpleMessage("사용한 트래픽(선택)"),
    "copiedPackageName": MessageLookupByLibrary.simpleMessage(
      "패키지 이름이 복사되었습니다",
    ),
    "copiedToClipboard": MessageLookupByLibrary.simpleMessage("클립보드에 복사되었습니다"),
    "copy": MessageLookupByLibrary.simpleMessage("복사"),
    "copyEnvVar": MessageLookupByLibrary.simpleMessage("환경 변수 복사"),
    "copyLink": MessageLookupByLibrary.simpleMessage("링크 복사"),
    "copySuccess": MessageLookupByLibrary.simpleMessage("복사 성공"),
    "core": MessageLookupByLibrary.simpleMessage("코어"),
    "coreAuthorizeFailed": MessageLookupByLibrary.simpleMessage(
      "코어 권한 부여를 완료하지 못했습니다. 아래 원본 메시지를 펼치면 수동 명령을 볼 수 있습니다.",
    ),
    "coreCapabilityNotEffective": MessageLookupByLibrary.simpleMessage(
      "코어 권한 부여가 적용되지 않았습니다: 실행 중인 코어에 CAP_NET_ADMIN이 없어 TUN이 작동하지 않을 수 있습니다",
    ),
    "coreConnected": MessageLookupByLibrary.simpleMessage("연결됨"),
    "coreErrorUnknown": MessageLookupByLibrary.simpleMessage(
      "코어가 원인을 확인할 수 없는 오류를 보고했습니다. 아래 원본 메시지를 펼쳐 보거나 복사할 수 있습니다.",
    ),
    "coreInfo": MessageLookupByLibrary.simpleMessage("코어 정보"),
    "coreLostRestarting": MessageLookupByLibrary.simpleMessage(
      "프록시 코어가 예기치 않게 중지되어 자동으로 다시 시작 중입니다. 재시작이 완료될 때까지 트래픽이 프록시로 보호되지 않습니다.",
    ),
    "coreLostStopped": MessageLookupByLibrary.simpleMessage(
      "프록시 코어가 중지되었고 자동 재시작을 실행할 수 없어 현재 트래픽이 프록시로 보호되지 않습니다. 코어 또는 앱을 수동으로 다시 시작하세요.",
    ),
    "coreMasqueTunnelClosed": MessageLookupByLibrary.simpleMessage(
      "연결 실패: MASQUE(WARP) 터널 연결이 닫혀 데이터를 보낼 수 없었습니다. 잠시 후 다시 시도하세요. 계속되면 다른 진입 노드나 출구 노드를 시도하세요.",
    ),
    "coreMountNosuid": MessageLookupByLibrary.simpleMessage(
      "코어가 nosuid로 마운트된 파일 시스템에 있어 파일 capability와 setuid가 적용되지 않습니다",
    ),
    "coreNodeConnectCanceled": MessageLookupByLibrary.simpleMessage(
      "연결 실패: 이번 연결 시도가 취소되었습니다. 잠시 후 다시 시도하고, 반복되면 다른 진입 또는 출구 노드를 사용해 보세요.",
    ),
    "coreNodeConnectFailed": MessageLookupByLibrary.simpleMessage(
      "연결 실패: 서버에 닿지 못했습니다. 네트워크를 확인하거나 다른 노드를 시도하세요.",
    ),
    "coreNodeConnectRefused": MessageLookupByLibrary.simpleMessage(
      "연결 실패: 서버가 연결을 거부했습니다. 노드가 더 이상 작동하지 않을 수 있습니다. 다른 노드를 시도하세요.",
    ),
    "coreNodeConnectTimeout": MessageLookupByLibrary.simpleMessage(
      "연결 실패: 서버 연결 시간이 초과되었습니다. 노드를 사용할 수 없을 수 있습니다. 다른 노드를 시도하거나 나중에 다시 시도하세요.",
    ),
    "coreNodeConnectionClosed": MessageLookupByLibrary.simpleMessage(
      "연결 실패: 노드와의 연결이 닫혀 데이터를 보내지 못했습니다. 잠시 후 다시 시도하고, 반복되면 다른 진입 또는 출구 노드를 사용해 보세요.",
    ),
    "coreNodeDnsFailed": MessageLookupByLibrary.simpleMessage(
      "연결 실패: DNS 해석에 실패했습니다. 네트워크와 DNS 설정을 확인하거나 다른 노드를 시도하세요.",
    ),
    "coreNodeDnsTunTransition": MessageLookupByLibrary.simpleMessage(
      "연결 실패: 터널 전환 중이라 DNS 해석이 완료되지 않았습니다. 전환이 끝난 뒤 다시 시도하세요. 반복되면 노드와 네트워크를 확인하세요.",
    ),
    "coreNodeTlsFailed": MessageLookupByLibrary.simpleMessage(
      "연결 실패: 서버와의 보안 연결(TLS)을 맺지 못했습니다. 노드 구성이 잘못되었을 수 있습니다. 확인하거나 다른 노드를 시도하세요.",
    ),
    "coreSocketError": MessageLookupByLibrary.simpleMessage(
      "코어와의 로컬 연결에 문제가 생겼습니다. 아래 원본 메시지를 펼쳐 보거나 복사할 수 있습니다. 반복되면 앱을 다시 시작하세요.",
    ),
    "coreStatus": MessageLookupByLibrary.simpleMessage("코어 부하 상세"),
    "coreSuspended": MessageLookupByLibrary.simpleMessage("일시 중지됨"),
    "coreWireGuardHandshakeFailed": MessageLookupByLibrary.simpleMessage(
      "연결 실패: 출구의 WireGuard 핸드셰이크가 완료되지 않았습니다. 나중에 다시 시도하거나 진입/출구 노드를 전환하세요.",
    ),
    "coreWireGuardServerDnsFailed": MessageLookupByLibrary.simpleMessage(
      "연결 실패: 출구의 WireGuard 서버 주소를 확인할 수 없었습니다. 출구 설정을 확인하거나 나중에 다시 시도하세요.",
    ),
    "coreXhttpTransportRejected": MessageLookupByLibrary.simpleMessage(
      "연결 실패: 진입 노드의 전송 방식이 서버에 거부되었습니다(xhttp 요청이 수락되지 않았습니다). 다른 진입 노드를 시도하거나 이 노드의 전송 설정을 확인하세요.",
    ),
    "country": MessageLookupByLibrary.simpleMessage("지역"),
    "countryOrRegion": MessageLookupByLibrary.simpleMessage("국가 / 지역"),
    "crashTest": MessageLookupByLibrary.simpleMessage("크래시 테스트"),
    "create": MessageLookupByLibrary.simpleMessage("생성"),
    "creationTime": MessageLookupByLibrary.simpleMessage("생성 시간"),
    "cubeGrid": MessageLookupByLibrary.simpleMessage("큐브 그리드"),
    "currentNode": MessageLookupByLibrary.simpleMessage("현재 노드"),
    "currentNodeAvailable": MessageLookupByLibrary.simpleMessage("현재 노드 사용 가능"),
    "currentNodeUnavailable": MessageLookupByLibrary.simpleMessage(
      "현재 노드 사용 불가",
    ),
    "currentNodeUnknown": MessageLookupByLibrary.simpleMessage("노드 상태를 알 수 없음"),
    "currentRulesAutonomous": MessageLookupByLibrary.simpleMessage(
      "현재 규칙: 자율 라우팅",
    ),
    "currentRulesManaged": MessageLookupByLibrary.simpleMessage("현재 규칙: 관리 모드"),
    "currentSelection": MessageLookupByLibrary.simpleMessage("현재 선택"),
    "currentTheme": MessageLookupByLibrary.simpleMessage("현재 테마"),
    "custom": MessageLookupByLibrary.simpleMessage("사용자 지정"),
    "customDashboardTitle": MessageLookupByLibrary.simpleMessage("사용자 지정 제목"),
    "customRuleSetUrl": MessageLookupByLibrary.simpleMessage("사용자 지정 규칙 세트 주소"),
    "customScriptOptions": MessageLookupByLibrary.simpleMessage("커스텀 규칙"),
    "customUrl": MessageLookupByLibrary.simpleMessage("사용자 지정 URL"),
    "cut": MessageLookupByLibrary.simpleMessage("잘라내기"),
    "daemonGuideNotes": MessageLookupByLibrary.simpleMessage(
      "와치독은 이 앱 자체의 체인, 규칙, 프로그램만 건드립니다. 다른 앱의 방화벽 상태를 수정하는 일은 절대 없습니다. 프록시와 함께 중지됩니다.",
    ),
    "daemonGuidePrereq": MessageLookupByLibrary.simpleMessage(
      "루트 모드가 실행 중이기만 하면 됩니다. 와치독은 모든 루트 모드의 일부이며 VPN 모드에서는 아무것도 하지 않습니다. 추가로 설치할 것은 없습니다.",
    ),
    "daemonGuideScenes": MessageLookupByLibrary.simpleMessage(
      "테더링을 쓰거나 네트워크를 자주 바꿀 때는 켜 두세요. 핫스팟 인터페이스는 생겼다 사라졌다 하며, 와치독이 없으면 캡처 규칙이 새 인터페이스를 조용히 놓칩니다.",
    ),
    "daemonGuideSteps": MessageLookupByLibrary.simpleMessage(
      "1. 기본적으로 켜져 있습니다(설정: 규칙 와치독).\n2. 루트 모드가 실행되는 동안 로컬 주소와 테더링 인터페이스를 감시하고, 변경되면 해당 모드의 규칙을 다시 적용합니다.\n3. 디버깅할 때만 끄세요. 모드는 계속 동작하지만 네트워크 변경 시 규칙 새로고침은 멈춥니다.",
    ),
    "daemonGuideTroubles": MessageLookupByLibrary.simpleMessage(
      "네트워크 변경 후 규칙이 오래된 것처럼 보임: 와치독이 켜져 있는지 확인한 뒤 프록시를 한 번 중지했다가 시작하세요.\n비정상 종료 후 남은 흔적: 다음 시작 때 와치독이 해당 모드의 정리를 실행합니다. 그래도 남으면 대시보드에서 프록시를 중지하면 같은 정리가 실행됩니다.",
    ),
    "dancingSquare": MessageLookupByLibrary.simpleMessage("댄싱 스퀘어"),
    "dark": MessageLookupByLibrary.simpleMessage("다크"),
    "darkIcon": MessageLookupByLibrary.simpleMessage("다크 아이콘"),
    "darkIconDesc": MessageLookupByLibrary.simpleMessage("앱 아이콘을 어두운 색계열로 전환"),
    "dashboard": MessageLookupByLibrary.simpleMessage("홈"),
    "dashboardAverage": m24,
    "dashboardTotal": MessageLookupByLibrary.simpleMessage("합계"),
    "dataAutoUpdate": MessageLookupByLibrary.simpleMessage("데이터 자동 업데이트"),
    "dataAutoUpdateDesc": MessageLookupByLibrary.simpleMessage(
      "지리 데이터와 내장 스크립트를 매일 자동 업데이트",
    ),
    "davCredentialsNotRestored": MessageLookupByLibrary.simpleMessage(
      "이 백업의 WebDAV 사용자 이름과 비밀번호를 해독할 수 없습니다(다른 기기나 설치에서 만든 백업일 수 있음). 비워 두었으니 백업 설정에서 다시 입력하세요.",
    ),
    "davHttpWarning": MessageLookupByLibrary.simpleMessage(
      "이 WebDAV 주소는 암호화되지 않은 HTTP를 사용합니다. 사용자 이름, 비밀번호, 백업 데이터가 평문으로 전송되어 네트워크 경로상의 다른 사람이 읽을 수 있습니다. HTTPS 주소를 사용하거나 완전히 신뢰하는 네트워크에서만 계속하세요.",
    ),
    "davUseHttpAnyway": MessageLookupByLibrary.simpleMessage("HTTP 그대로 사용"),
    "days": m25,
    "defaultGateway": MessageLookupByLibrary.simpleMessage("게이트웨이"),
    "defaultNameserver": MessageLookupByLibrary.simpleMessage("기본 네임서버"),
    "defaultNameserverDesc": MessageLookupByLibrary.simpleMessage("DNS 서버 해석"),
    "defaultSort": MessageLookupByLibrary.simpleMessage("기본순 정렬"),
    "defaultText": MessageLookupByLibrary.simpleMessage("기본값"),
    "delay": MessageLookupByLibrary.simpleMessage("지연 시간"),
    "delayAnimation": MessageLookupByLibrary.simpleMessage("테스트 애니메이션"),
    "delayAnimationDesc": MessageLookupByLibrary.simpleMessage(
      "테스트 진행 중 표시할 애니메이션 변경",
    ),
    "delayHistoryEmpty": MessageLookupByLibrary.simpleMessage(
      "아직 기록이 없습니다. 지연 테스트를 실행하면 결과가 여기에 표시됩니다.",
    ),
    "delayHistoryOff": MessageLookupByLibrary.simpleMessage("기록이 꺼져 있습니다"),
    "delayHistoryOffDesc": MessageLookupByLibrary.simpleMessage(
      "켜면 지금부터의 지연 테스트 결과가 이 기기에 7일간만 저장되어 빠르고 안정적인 노드를 확인할 수 있습니다. 데이터는 기기 밖으로 나가지 않습니다.",
    ),
    "delayHistoryUsage": m26,
    "delaySort": MessageLookupByLibrary.simpleMessage("지연 시간순 정렬"),
    "delete": MessageLookupByLibrary.simpleMessage("삭제"),
    "deleteMemberTip": m27,
    "deleteMultipTip": m28,
    "deleteTip": m29,
    "deleteTunnel": MessageLookupByLibrary.simpleMessage("포워딩 삭제"),
    "desc": MessageLookupByLibrary.simpleMessage(
      "Angela Mihomo는 Mihomo 코어를 기반으로 하는 크로스 플랫폼 프록시 클라이언트로, 체인 프록시, 시스템 수준의 유출 방지, 즉시 사용 가능한 경험에 중점을 두며 GPL-3.0 라이선스 하에 독립적으로 개발 및 배포됩니다。",
    ),
    "destination": MessageLookupByLibrary.simpleMessage("목적지 주소"),
    "destinationGeoIP": MessageLookupByLibrary.simpleMessage("목적지 GeoIP"),
    "destinationIPASN": MessageLookupByLibrary.simpleMessage("목적지 IP ASN"),
    "details": MessageLookupByLibrary.simpleMessage("상세 정보"),
    "detectionTip": MessageLookupByLibrary.simpleMessage(
      "타사 API를 사용하므로 참고용으로만 확인하세요",
    ),
    "developerMode": MessageLookupByLibrary.simpleMessage("개발자 모드"),
    "developerModeDesc": MessageLookupByLibrary.simpleMessage(
      "로그와 디버깅 항목이 늘어납니다. 보통은 켤 필요가 없습니다",
    ),
    "developerModeEnableTip": MessageLookupByLibrary.simpleMessage(
      "개발자 모드가 활성화되었습니다.",
    ),
    "diagnosisAdviceFailed": MessageLookupByLibrary.simpleMessage(
      "기록상 표시된 단계에서 끊겼습니다. 증거 줄은 기록 원문입니다. 먼저 그 단계를 고치거나 아래에서 미리보기와 함께 규칙을 추가하세요.",
    ),
    "diagnosisAdviceUnknown": MessageLookupByLibrary.simpleMessage(
      "이 기록에는 실패 증거가 있는 단계가 없어 추측하지 않습니다. 앱이 계속 실패하면 다시 실행해 최신 연결을 확인하세요.",
    ),
    "dialerIp4pConvert": MessageLookupByLibrary.simpleMessage("IP4P 변환 활성화"),
    "dialerIp4pConvertDesc": MessageLookupByLibrary.simpleMessage(
      "IP4P 주소를 일반 IPv6로 변환",
    ),
    "direct": MessageLookupByLibrary.simpleMessage("직접 연결"),
    "directNameserver": MessageLookupByLibrary.simpleMessage("직접 연결용 네임서버"),
    "directNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "직접 연결 도메인 해석",
    ),
    "directNameserverFollowPolicy": MessageLookupByLibrary.simpleMessage(
      "직접 연결 DNS도 정책 준수",
    ),
    "directNameserverFollowPolicyDesc": MessageLookupByLibrary.simpleMessage(
      "직접 DNS도 분기 규칙을 따름",
    ),
    "disableQuic": MessageLookupByLibrary.simpleMessage("QUIC 비활성화"),
    "disableQuicDesc": MessageLookupByLibrary.simpleMessage(
      "특정 네트워크 문제를 완화하기 위해 QUIC 비활성화",
    ),
    "disableQuicManagedDesc": MessageLookupByLibrary.simpleMessage(
      "스크립트 사용 시 QUIC 비활성화가 적용되지 않습니다",
    ),
    "disabled": MessageLookupByLibrary.simpleMessage("사용 안 함"),
    "disclaimer": MessageLookupByLibrary.simpleMessage("면책 조항"),
    "disclaimerDesc": MessageLookupByLibrary.simpleMessage(
      "본 소프트웨어는 오픈 소스 무료 소프트웨어이며, 학습 및 테스트 목적으로만 제공됩니다. 프록시 제공업체의 행위는 본 소프트웨어와 무관합니다.",
    ),
    "discoverNewVersion": MessageLookupByLibrary.simpleMessage(
      "새로운 버전을 발견했습니다",
    ),
    "discovery": MessageLookupByLibrary.simpleMessage("새 버전 발견"),
    "discussionGroup": MessageLookupByLibrary.simpleMessage("토론 그룹"),
    "dnsCacheClearFailed": MessageLookupByLibrary.simpleMessage(
      "DNS 캐시를 지우지 못했습니다. 코어가 준비되지 않았거나 요청을 거부했습니다",
    ),
    "dnsCacheCleared": MessageLookupByLibrary.simpleMessage(
      "FakeIP 및 DNS 캐시를 지웠습니다",
    ),
    "dnsDesc": MessageLookupByLibrary.simpleMessage("DNS 관련 설정 업데이트"),
    "dnsHijack": MessageLookupByLibrary.simpleMessage("DNS 하이재킹"),
    "dnsHijackDesc": MessageLookupByLibrary.simpleMessage(
      "시스템 DNS를 인계받아 코어에서 처리",
    ),
    "dnsIpv6Desc": MessageLookupByLibrary.simpleMessage("DNS 응답에 IPv6 주소 허용"),
    "dnsMode": MessageLookupByLibrary.simpleMessage("DNS 모드"),
    "dnsModeFakeIpDesc": MessageLookupByLibrary.simpleMessage(
      "FakeIP를 나눠 주고 도메인 이름으로 규칙을 맞춥니다. 기본값입니다.",
    ),
    "dnsModeHostsDesc": MessageLookupByLibrary.simpleMessage(
      "hosts 구성으로 이름을 해석합니다.",
    ),
    "dnsModeNormalDesc": MessageLookupByLibrary.simpleMessage(
      "실제 IP로 응답하고 IP로 규칙을 맞춥니다.",
    ),
    "dnsModeRedirHostDesc": MessageLookupByLibrary.simpleMessage(
      "fake-ip처럼 도메인 이름으로 규칙을 맞추지만 실제 IP로 응답합니다.",
    ),
    "dnsQuery": MessageLookupByLibrary.simpleMessage("DNS 조회"),
    "dnsQueryCompare": MessageLookupByLibrary.simpleMessage("비교"),
    "dnsQueryCompareDesc": MessageLookupByLibrary.simpleMessage(
      "규칙, 시스템 DNS, 지정 서버로 동시에 확인해 오염과 분류 차이를 찾습니다",
    ),
    "dnsQueryDesc": MessageLookupByLibrary.simpleMessage(
      "도메인이 실제로 어떤 IP로 해석되는지 확인하고, DNS별 결과를 비교해 오염을 찾을 수 있습니다",
    ),
    "dnsQueryDescShort": MessageLookupByLibrary.simpleMessage(
      "도메인 해석과 DNS 결과 비교",
    ),
    "dnsQueryFakeIpOff": m30,
    "dnsQueryFakeIpOn": m31,
    "dnsQueryFilterBlackHit": MessageLookupByLibrary.simpleMessage("블랙리스트 포함"),
    "dnsQueryFilterBlackMiss": MessageLookupByLibrary.simpleMessage(
      "블랙리스트 미포함",
    ),
    "dnsQueryFilterRuleFake": MessageLookupByLibrary.simpleMessage(
      "규칙 판정 fake-ip",
    ),
    "dnsQueryFilterRuleReal": MessageLookupByLibrary.simpleMessage(
      "규칙 판정 real-ip",
    ),
    "dnsQueryFilterWhiteHit": MessageLookupByLibrary.simpleMessage("화이트리스트 포함"),
    "dnsQueryFilterWhiteMiss": MessageLookupByLibrary.simpleMessage(
      "화이트리스트 미포함",
    ),
    "dnsQueryHint": MessageLookupByLibrary.simpleMessage("도메인"),
    "dnsQueryHostsHit": m32,
    "dnsQueryNoRecords": MessageLookupByLibrary.simpleMessage("레코드 없음"),
    "dnsQueryNormalMode": MessageLookupByLibrary.simpleMessage(
      "Normal: 실제 IP를 반환하며, 규칙은 IP로 매칭합니다",
    ),
    "dnsQueryRedirHost": MessageLookupByLibrary.simpleMessage(
      "Redir-Host: 실제 IP를 반환하며, 연결 시 도메인으로 복원합니다",
    ),
    "dnsQueryServer": MessageLookupByLibrary.simpleMessage("DNS 서버"),
    "dnsQueryServerHint": MessageLookupByLibrary.simpleMessage(
      "예: 1.1.1.1, https://cloudflare-dns.com/dns-query",
    ),
    "dnsQueryServerInvalid": MessageLookupByLibrary.simpleMessage(
      "DNS 서버 형식이 올바르지 않습니다",
    ),
    "dnsQueryStopped": MessageLookupByLibrary.simpleMessage(
      "프록시가 실행 중이 아니어서 \"규칙 따르기\"를 사용할 수 없습니다",
    ),
    "dnsQuerySystem": MessageLookupByLibrary.simpleMessage("시스템 DNS"),
    "dnsQueryViaDirect": MessageLookupByLibrary.simpleMessage(
      "최종 출구는 DIRECT, 코어가 로컬에서 확인 후 직접 연결",
    ),
    "dnsQueryViaDirectHosts": MessageLookupByLibrary.simpleMessage(
      "최종 출구는 DIRECT, Hosts 주소로 직접 연결",
    ),
    "dnsQueryViaProxy": m33,
    "dnsQueryViaProxyHosts": m34,
    "dnsQueryViaReject": MessageLookupByLibrary.simpleMessage("규칙에 의해 거부"),
    "dnsResolution": MessageLookupByLibrary.simpleMessage("DNS 확인"),
    "doYouWantToPass": MessageLookupByLibrary.simpleMessage("다음 요청을 허용하시겠습니까:"),
    "domain": MessageLookupByLibrary.simpleMessage("도메인"),
    "doubleBounce": MessageLookupByLibrary.simpleMessage("더블 바운스"),
    "download": MessageLookupByLibrary.simpleMessage("하향 속도"),
    "downloadSpeed": MessageLookupByLibrary.simpleMessage("다운로드 속도"),
    "dozeSuspend": MessageLookupByLibrary.simpleMessage("절전 모드 연동"),
    "dozeSuspendDesc": MessageLookupByLibrary.simpleMessage(
      "시스템 Doze 절전 모드와 동기화",
    ),
    "dualRing": MessageLookupByLibrary.simpleMessage("듀얼 링"),
    "dualSwitchGuideBody": MessageLookupByLibrary.simpleMessage(
      "데스크톱에서는 둘을 함께 켜는 것이 일반적인 기본값입니다. 중복이 아니라 분담입니다.\n\n시스템 프록시를 따르는 앱은 이 기기의 혼합 포트에 직접 연결되어 코어가 전체 도메인 이름을 받습니다. 프록시를 무시하는 앱(게임, UDP, 자체 네트워크 스택 등)은 TUN이 IP 계층에서 잡습니다. 로컬 포트로 되돌아오는 루프백 트래픽은 TUN에 들어가지 않으므로 순환도 이중 처리도 없습니다.\n\n시스템 프록시만 켜면 프록시를 무시하는 앱이 코어를 우회해 직접 연결되어 새어 나갑니다. TUN만 켜면 동작은 하지만 도메인 직접 전달 경로를 잃어, 도메인은 fake-ip 매핑이나 스니핑으로만 복원할 수 있어 규칙 판정 정밀도가 한 단계 낮아집니다.\n\nAndroid는 다릅니다. 시스템 프록시는 VPN 서비스(VpnService)를 통해서만 앱에 전달할 수 있습니다. 시스템 프록시만 켜고 VPN을 끄면 프록시 주소만 알리는 경로 없는 VPN 서비스가 만들어져 트래픽을 전혀 가로채지 않습니다(VPN 아이콘은 표시됩니다). 프록시를 따르는 앱은 코어를 쓰고 나머지는 직접 연결되어 새어 나갑니다. 데스크톱에서 시스템 프록시만 켠 것과 같습니다. Android 10 미만에서는 지원되지 않습니다.",
    ),
    "dualSwitchGuideTitle": MessageLookupByLibrary.simpleMessage(
      "TUN과 시스템 프록시: 함께 켜는 분담",
    ),
    "dynamicColor": MessageLookupByLibrary.simpleMessage("동적 색상"),
    "edit": MessageLookupByLibrary.simpleMessage("편집"),
    "editRoute": MessageLookupByLibrary.simpleMessage("라우팅 편집"),
    "editTunnel": MessageLookupByLibrary.simpleMessage("포워딩 편집"),
    "editUser": MessageLookupByLibrary.simpleMessage("사용자 편집"),
    "emptyTip": m35,
    "enableOverride": MessageLookupByLibrary.simpleMessage("오버라이드 활성화"),
    "enableOverrideDesc": MessageLookupByLibrary.simpleMessage(
      "실행 전에 오버라이드 적용",
    ),
    "enableRecording": MessageLookupByLibrary.simpleMessage("기록 켜기"),
    "enableTraySpeed": MessageLookupByLibrary.simpleMessage("속도 표시"),
    "enableTraySpeedDesc": MessageLookupByLibrary.simpleMessage(
      "메뉴 막대에 업/다운로드 속도 표시",
    ),
    "enabled": MessageLookupByLibrary.simpleMessage("사용 중"),
    "endpointIndependentNat": MessageLookupByLibrary.simpleMessage("NAT 향상"),
    "endpointIndependentNatConfirmDesc": MessageLookupByLibrary.simpleMessage(
      "Endpoint-Independent NAT를 활성화하면 성능이 약간 저하될 수 있습니다. 필요한 경우에만 설정하세요",
    ),
    "endpointIndependentNatDesc": MessageLookupByLibrary.simpleMessage(
      "UDP / P2P 앱의 네트워크 환경 최적화",
    ),
    "enhanceCatBackground": MessageLookupByLibrary.simpleMessage("백그라운드 및 유지"),
    "enhanceCatConnection": MessageLookupByLibrary.simpleMessage("연결 및 트래픽"),
    "enhanceCatEngine": MessageLookupByLibrary.simpleMessage("엔진 및 성능"),
    "enhanceCatSystem": MessageLookupByLibrary.simpleMessage("시스템 및 알림"),
    "entries": MessageLookupByLibrary.simpleMessage("개 항목"),
    "exclude": MessageLookupByLibrary.simpleMessage("최근 앱 목록에서 숨기기"),
    "excludeChina": MessageLookupByLibrary.simpleMessage("중국 트래픽 제외"),
    "excludeChinaDesc": MessageLookupByLibrary.simpleMessage("중국 QUIC 트래픽만 허용"),
    "excludeDesc": MessageLookupByLibrary.simpleMessage("최근 실행 앱 목록에서 앱 숨기기"),
    "existsTip": m36,
    "exit": MessageLookupByLibrary.simpleMessage("종료"),
    "exitHealthConsistency": MessageLookupByLibrary.simpleMessage("출구 일관성"),
    "exitHealthConsistent": MessageLookupByLibrary.simpleMessage("일치"),
    "exitHealthDesc": MessageLookupByLibrary.simpleMessage(
      "출구 확인을 위해 Cloudflare와 ip.sb의 trace 에코 엔드포인트에만 연결하며, ASN과 국가는 기기 내 로컬 데이터베이스로 판정합니다. 출구 정보가 제3자 점검 사이트로 전송되지 않습니다. 탭할 때만 실행됩니다.",
    ),
    "exitHealthFailed": MessageLookupByLibrary.simpleMessage(
      "점검 실패: 프로브가 응답하지 않습니다. 연결을 확인한 뒤 다시 시도하세요.",
    ),
    "exitHealthInconsistent": MessageLookupByLibrary.simpleMessage(
      "불일치(두 소스가 보는 국가가 다름)",
    ),
    "exitHealthIpv4Exit": MessageLookupByLibrary.simpleMessage("IPv4 출구"),
    "exitHealthIpv6Exit": MessageLookupByLibrary.simpleMessage("IPv6 출구"),
    "exitHealthIpv6Leak": MessageLookupByLibrary.simpleMessage("IPv6 유출"),
    "exitHealthLeakConfirmed": MessageLookupByLibrary.simpleMessage(
      "유출됨(IPv6 출구가 다른 ASN, 다른 국가)",
    ),
    "exitHealthNoAnswer": MessageLookupByLibrary.simpleMessage("응답 없음"),
    "exitHealthNoIpv4": MessageLookupByLibrary.simpleMessage(
      "비교할 IPv4 출구가 없습니다",
    ),
    "exitHealthNoIpv6": MessageLookupByLibrary.simpleMessage("IPv6 출구 없음"),
    "exitHealthNoLeak": MessageLookupByLibrary.simpleMessage(
      "유출 없음(IPv4 출구와 같은 ASN)",
    ),
    "exitHealthRun": MessageLookupByLibrary.simpleMessage("점검 시작"),
    "exitHealthSourceCloudflare": MessageLookupByLibrary.simpleMessage(
      "Cloudflare에서 본 출구",
    ),
    "exitHealthSourceIpSb": MessageLookupByLibrary.simpleMessage(
      "ip.sb에서 본 출구",
    ),
    "exitHealthSuspicious": MessageLookupByLibrary.simpleMessage(
      "의심됨(다른 ASN, 같은 국가)",
    ),
    "exitHealthTitle": MessageLookupByLibrary.simpleMessage("출구 상태 점검"),
    "exitHealthUnknown": MessageLookupByLibrary.simpleMessage(
      "판정 불가(ASN 또는 국가 누락)",
    ),
    "expand": MessageLookupByLibrary.simpleMessage("표준"),
    "experimental": MessageLookupByLibrary.simpleMessage("실험적 기능"),
    "experimentalDesc": MessageLookupByLibrary.simpleMessage(
      "실험적 설정 (주의해서 사용하세요)",
    ),
    "expirationTime": MessageLookupByLibrary.simpleMessage("만료 시간"),
    "expired": MessageLookupByLibrary.simpleMessage("만료됨"),
    "export": MessageLookupByLibrary.simpleMessage("내보내기"),
    "exportFile": MessageLookupByLibrary.simpleMessage("파일 내보내기"),
    "exportLogs": MessageLookupByLibrary.simpleMessage("로그 내보내기"),
    "exportSuccess": MessageLookupByLibrary.simpleMessage("내보내기 성공"),
    "expressiveScheme": MessageLookupByLibrary.simpleMessage("익스프레시브"),
    "externalController": MessageLookupByLibrary.simpleMessage("외부 제어"),
    "externalControllerDesc": MessageLookupByLibrary.simpleMessage(
      "기본값은 꺼짐입니다. 켜면 127.0.0.1에서만 수신하고 아래 비밀 키가 필요하며, 다른 기기에서는 연결할 수 없습니다.",
    ),
    "externalLink": MessageLookupByLibrary.simpleMessage("외부 링크"),
    "externalResources": MessageLookupByLibrary.simpleMessage("외부 리소스"),
    "fadingCircle": MessageLookupByLibrary.simpleMessage("페이딩 서클"),
    "fadingCube": MessageLookupByLibrary.simpleMessage("페이딩 큐브"),
    "fadingFour": MessageLookupByLibrary.simpleMessage("페이딩 포 스퀘어"),
    "fadingGrid": MessageLookupByLibrary.simpleMessage("페이딩 그리드"),
    "fakeIpDisableMapping": MessageLookupByLibrary.simpleMessage(
      "FakeIP 매핑 비활성화",
    ),
    "fakeIpDisableMappingDesc": MessageLookupByLibrary.simpleMessage(
      "FakeIP 도메인 대응 기록 중지",
    ),
    "fakeIpFilterBlacklistDesc": MessageLookupByLibrary.simpleMessage(
      "목록에 있는 도메인은 실제 IP를, 나머지는 모두 FakeIP를 받습니다.",
    ),
    "fakeIpFilterMode": MessageLookupByLibrary.simpleMessage("FakeIP 필터 모드"),
    "fakeIpFilterModeDesc": MessageLookupByLibrary.simpleMessage(
      "FakeIP 필터 동작 모드 지정",
    ),
    "fakeIpFilterRuleDesc": MessageLookupByLibrary.simpleMessage(
      "필터 목록을 규칙으로 사용해 도메인마다 결정합니다.",
    ),
    "fakeIpFilterWhitelistDesc": MessageLookupByLibrary.simpleMessage(
      "목록에 있는 도메인만 FakeIP를 받고, 나머지는 모두 실제 IP를 받습니다.",
    ),
    "fakeipFilter": MessageLookupByLibrary.simpleMessage("FakeIP 필터 목록"),
    "fakeipFilterDesc": MessageLookupByLibrary.simpleMessage(
      "목록 도메인은 FakeIP 미사용",
    ),
    "fakeipRange": MessageLookupByLibrary.simpleMessage("FakeIP 범위"),
    "fakeipRangeV6": MessageLookupByLibrary.simpleMessage("FakeIPv6 범위"),
    "fakeipTtl": MessageLookupByLibrary.simpleMessage("FakeIP 유효 기간"),
    "fallback": MessageLookupByLibrary.simpleMessage("폴백 DNS"),
    "fallbackConcurrent": MessageLookupByLibrary.simpleMessage("폴백 동시 쿼리"),
    "fallbackConcurrentDesc": MessageLookupByLibrary.simpleMessage(
      "기본 DNS와 폴백 DNS 동시 조회",
    ),
    "fallbackDesc": MessageLookupByLibrary.simpleMessage("주로 해외 도메인 해석에 사용"),
    "fallbackDomainDesc": MessageLookupByLibrary.simpleMessage(
      "이 목록의 도메인은 항상 예비 DNS로 해석합니다",
    ),
    "fallbackFilter": MessageLookupByLibrary.simpleMessage("폴백 필터"),
    "fallbackIpcidrDesc": MessageLookupByLibrary.simpleMessage(
      "이 대역은 오염으로 보고 예비 DNS 사용",
    ),
    "fast": MessageLookupByLibrary.simpleMessage("빠름"),
    "fcmAndroidTip": MessageLookupByLibrary.simpleMessage(
      " 시스템 권한 문제로 Android에서는 더 정확한 결과를 위해 네트워크 설정의 \'VPN 우회 허용\' 옵션을 꺼야 할 수 있습니다",
    ),
    "fcmOptimization": MessageLookupByLibrary.simpleMessage("FCM 최적화"),
    "fcmOptimizationDesc": MessageLookupByLibrary.simpleMessage(
      "FCM 직접 연결 시 네트워크 안정성 향상",
    ),
    "fcmTip": MessageLookupByLibrary.simpleMessage(
      "Firebase Cloud Messaging(FCM)은 크로스 플랫폼 메시징 솔루션으로, 연결 지원 여부는 기기와 네트워크 환경에 따라 달라지므로 표시 결과는 참고용입니다.",
    ),
    "fidelityScheme": MessageLookupByLibrary.simpleMessage("피델리티"),
    "file": MessageLookupByLibrary.simpleMessage("파일"),
    "fileDesc": MessageLookupByLibrary.simpleMessage("로컬 프로필 파일 업로드"),
    "fileIsUpdate": MessageLookupByLibrary.simpleMessage(
      "파일이 수정되었습니다. 저장하시겠습니까?",
    ),
    "filterSystemApp": MessageLookupByLibrary.simpleMessage("시스템 앱 제외"),
    "findProcessAlwaysDesc": MessageLookupByLibrary.simpleMessage(
      "모든 연결의 소유 프로세스를 조회합니다. 프로세스 규칙이 가장 잘 맞지만 비용이 조금 더 듭니다.",
    ),
    "findProcessMode": MessageLookupByLibrary.simpleMessage("프로세스 검색"),
    "findProcessModeDesc": MessageLookupByLibrary.simpleMessage(
      "활성화 시 프로세스 매칭 검색 가능",
    ),
    "findProcessOffDesc": MessageLookupByLibrary.simpleMessage(
      "프로세스를 전혀 조회하지 않습니다. 프로세스 이름 규칙이 맞지 않으며 비용이 가장 낮습니다.",
    ),
    "findProcessStrictDesc": MessageLookupByLibrary.simpleMessage(
      "규칙에 프로세스 이름이 필요할 때만 프로세스를 조회합니다. 기본값입니다.",
    ),
    "flagged": MessageLookupByLibrary.simpleMessage("표시됨"),
    "flushDnsOnNetworkChange": MessageLookupByLibrary.simpleMessage(
      "DNS 캐시 지우기",
    ),
    "flushDnsOnNetworkChangeDesc": MessageLookupByLibrary.simpleMessage(
      "네트워크 변경 시 DNS 캐시 지우기",
    ),
    "foldingCube": MessageLookupByLibrary.simpleMessage("폴딩 큐브"),
    "fontFamily": MessageLookupByLibrary.simpleMessage("글꼴"),
    "forceDnsMapping": MessageLookupByLibrary.simpleMessage("강제 DNS 매핑"),
    "forceDnsMappingDesc": MessageLookupByLibrary.simpleMessage(
      "DNS 결과로 도메인을 연결에 대응",
    ),
    "forceDomain": MessageLookupByLibrary.simpleMessage("강제 스니핑 도메인"),
    "forceDomainDesc": MessageLookupByLibrary.simpleMessage("목록 도메인 항상 검사"),
    "forceGCDesc": MessageLookupByLibrary.simpleMessage(
      "코어 메모리 가비지 컬렉션을 강제 실행하시겠습니까? (실험적 기능)",
    ),
    "forceGCTitle": MessageLookupByLibrary.simpleMessage("강제 가비지 컬렉션"),
    "formatError": MessageLookupByLibrary.simpleMessage(
      "형식이 올바르지 않습니다. 입력란의 안내에 맞게 수정한 뒤 다시 시도하세요.",
    ),
    "fourColumns": MessageLookupByLibrary.simpleMessage("4열"),
    "frontMissing": m37,
    "frontProxy": MessageLookupByLibrary.simpleMessage("전치 프록시"),
    "frontUdpUnsupported": MessageLookupByLibrary.simpleMessage(
      "현재 전치 노드가 UDP를 지원하지 않습니다. 설정을 확인하세요",
    ),
    "fruitSaladScheme": MessageLookupByLibrary.simpleMessage("프루트 샐러드"),
    "fullRestart": MessageLookupByLibrary.simpleMessage("콜드 재시작"),
    "fullRestartDesc": MessageLookupByLibrary.simpleMessage(
      "코어를 완전히 재시작하여 메모리를 더 확실하게 해제",
    ),
    "gcStats": MessageLookupByLibrary.simpleMessage("GC 횟수 / CPU"),
    "general": MessageLookupByLibrary.simpleMessage("일반"),
    "generalDesc": MessageLookupByLibrary.simpleMessage("글로벌 일반 설정 변경"),
    "generate": MessageLookupByLibrary.simpleMessage("생성"),
    "generateFromPrivateKey": MessageLookupByLibrary.simpleMessage("개인키에서 생성"),
    "generateSecret": MessageLookupByLibrary.simpleMessage("생성"),
    "geoBuiltInResources": MessageLookupByLibrary.simpleMessage("GEO 내장 리소스"),
    "geoData": MessageLookupByLibrary.simpleMessage("Geo 데이터"),
    "geoDataNotDownloaded": MessageLookupByLibrary.simpleMessage(
      "아직 다운로드되지 않음",
    ),
    "geoDataUpToDate": MessageLookupByLibrary.simpleMessage("지리 데이터가 최신 상태입니다"),
    "geoDataUpdate": MessageLookupByLibrary.simpleMessage("지리 데이터 업데이트"),
    "geoDataUpdateFailed": MessageLookupByLibrary.simpleMessage(
      "지리 데이터 업데이트에 실패했습니다. 네트워크를 확인하고 다시 시도하세요",
    ),
    "geoDataUpdated": MessageLookupByLibrary.simpleMessage("지리 데이터가 업데이트되었습니다"),
    "geoDataVerifyFailed": MessageLookupByLibrary.simpleMessage(
      "다운로드한 지리 데이터의 검증에 실패하여 삭제했습니다. 다시 시도하세요",
    ),
    "geoItemUpdated": m38,
    "geoSyncAllDone": MessageLookupByLibrary.simpleMessage(
      "지리 데이터를 모두 동기화했습니다",
    ),
    "geoSyncCancelled": MessageLookupByLibrary.simpleMessage(
      "도시 데이터 동기화가 취소되었습니다",
    ),
    "geoSyncFailed": MessageLookupByLibrary.simpleMessage("지리 데이터 동기화에 실패했습니다"),
    "geoSyncFailedRemedy": MessageLookupByLibrary.simpleMessage(
      "위 항목을 다운로드하지 못했습니다. 프록시 연결이 정상인지 확인한 뒤 다시 시도하세요.",
    ),
    "geoUnsignedCustomSource": MessageLookupByLibrary.simpleMessage(
      "사용자 지정 소스 · 서명 없음(프로젝트 서명 없음)",
    ),
    "geodataLoader": MessageLookupByLibrary.simpleMessage("GEO 절전 메모리"),
    "geodataLoaderDesc": MessageLookupByLibrary.simpleMessage(
      "메모리 사용량이 적은 GEO 로더 사용",
    ),
    "geodataUse": MessageLookupByLibrary.simpleMessage("GEO로드"),
    "geoipCode": MessageLookupByLibrary.simpleMessage("GeoIP 코드"),
    "geoipFilterDesc": MessageLookupByLibrary.simpleMessage("IP 위치로 예비 DNS 검증"),
    "gestureHintCollapseGroups": MessageLookupByLibrary.simpleMessage(
      "제목 더블클릭으로 모든 그룹 접기",
    ),
    "gestureHintCopy": MessageLookupByLibrary.simpleMessage("길게 누르거나 우클릭해 복사"),
    "gestureHintDelete": MessageLookupByLibrary.simpleMessage("길게 눌러 삭제"),
    "gestureHintDragMove": MessageLookupByLibrary.simpleMessage(
      "길게 눌러 드래그해 이동",
    ),
    "gestureHintDragSort": MessageLookupByLibrary.simpleMessage("드래그해 순서 변경"),
    "gestureHintEdit": MessageLookupByLibrary.simpleMessage("길게 눌러 편집"),
    "gestureHintExitDetail": MessageLookupByLibrary.simpleMessage(
      "길게 눌러 출구 상세 보기",
    ),
    "gestureHintModeSheet": MessageLookupByLibrary.simpleMessage("길게 눌러 모드 설정"),
    "gestureHintNodeActions": MessageLookupByLibrary.simpleMessage(
      "길게 눌러 미리보기, 우클릭 메뉴",
    ),
    "gestureHintProfileActions": MessageLookupByLibrary.simpleMessage(
      "길게 눌러 설정 미리보기, 우클릭 메뉴",
    ),
    "gestureHintRestartCore": MessageLookupByLibrary.simpleMessage(
      "길게 눌러 코어 재시작",
    ),
    "getOriginRules": MessageLookupByLibrary.simpleMessage("원래 규칙 가져오기"),
    "global": MessageLookupByLibrary.simpleMessage("글로벌"),
    "globalDelayTest": MessageLookupByLibrary.simpleMessage("전체 연동 지연 테스트"),
    "globalDelayTestDone": MessageLookupByLibrary.simpleMessage("테스트 완료"),
    "globalDelayTestFailed": MessageLookupByLibrary.simpleMessage("실패"),
    "globalDelayTesting": MessageLookupByLibrary.simpleMessage("테스트 중"),
    "go": MessageLookupByLibrary.simpleMessage("이동"),
    "goDownload": MessageLookupByLibrary.simpleMessage("다운로드 이동"),
    "groupNodeCount": m39,
    "groupOrderTip": MessageLookupByLibrary.simpleMessage(
      "위에서부터 순서대로 매칭되며, 드래그하여 순서 변경",
    ),
    "guardianAphrodite": MessageLookupByLibrary.simpleMessage("아프로디테"),
    "guardianApollo": MessageLookupByLibrary.simpleMessage("아폴론"),
    "guardianAres": MessageLookupByLibrary.simpleMessage("아레스"),
    "guardianArtemis": MessageLookupByLibrary.simpleMessage("아르테미스"),
    "guardianAstraea": MessageLookupByLibrary.simpleMessage("아스트라이아"),
    "guardianHades": MessageLookupByLibrary.simpleMessage("하데스"),
    "guardianHermes": MessageLookupByLibrary.simpleMessage("헤르메스"),
    "guardianKronos": MessageLookupByLibrary.simpleMessage("크로노스"),
    "guardianLine": m40,
    "guardianPoseidon": MessageLookupByLibrary.simpleMessage("포세이돈"),
    "guardianThemis": MessageLookupByLibrary.simpleMessage("테미스"),
    "guardianUranus": MessageLookupByLibrary.simpleMessage("우라노스"),
    "guardianZeus": MessageLookupByLibrary.simpleMessage("제우스"),
    "guideAcademicBody": MessageLookupByLibrary.simpleMessage(
      "무엇인가요: 학회·컨퍼런스, 연구 데이터베이스, 저널, 연구 도구(Hugging Face, Docker, Stack Overflow 등)를 별도 그룹으로 묶어 저널 로그인과 연구 다운로드에 안정적인 출구를 고를 수 있습니다.\n기본값: 기본 프록시입니다. 구독을 가져오면 바로 사용할 수 있고 설정이 필요 없습니다.\n사용법: 프록시 페이지에서 학술 그룹을 눌러 장기적으로 안정적인 노드나 지역 그룹을 고르세요. 고르지 않으면 기본 프록시를 따릅니다.\n바뀌는 점: 학술·연구 도메인에만 영향을 줍니다. 국내 학술 사이트는 여전히 직접 연결되고 다른 라우팅은変わ지 않습니다.\n자주 묻는 문제: 저널이 지역 오류를 표시하면 이 그룹을 소속 기관 지역의 출구로 바꾸고 새로고침하세요. 다운로드가 느리면 자동 선택으로 바꾸세요.",
    ),
    "guideAcademicTitle": MessageLookupByLibrary.simpleMessage("학술·연구 그룹"),
    "guideClearHealthBody": MessageLookupByLibrary.simpleMessage(
      "내용: 모든 기록 샘플과 로컬 기록 파일을 삭제합니다. 노드, 설정, 현재 연결에는 영향을 주지 않습니다.",
    ),
    "guideClearHealthTitle": MessageLookupByLibrary.simpleMessage("기록 지우기"),
    "guideCoexistenceBody": MessageLookupByLibrary.simpleMessage(
      "내용: 내장 그룹 네트워크와 프록시는 TUN 하나, DNS 경로 하나, 시스템 프록시 설정 하나를 공유합니다. 이 목록은 면마다 어느 쪽이 우선인지 보여줍니다: 테일넷 경로, MagicDNS 이름, 시스템 프록시 우회, TUN 캡처, 출구 DNS. 기본값으로 항목은 시작할 때마다 꺼져 있고, 꺼진 동안 테일넷 트래픽은 직접 그대로입니다. 켜면 테일넷 주소는 항목으로 가고 기기 이름은 그 리졸버로 해석되며, 테일넷 이름과 범위가 시스템 프록시 우회에 자동으로 추가되어 브라우저가 먼저 프록시 포트로 넘기지 않습니다. 내 우회 목록은 바뀌지 않고 끄면 그대로 돌아옵니다. 확인이 필요한 줄에는 고치는 법이 적혀 있습니다. 여기서 자동으로 바꾸는 것은 없습니다.",
    ),
    "guideCoexistenceTitle": MessageLookupByLibrary.simpleMessage("공존 점검"),
    "guideConcurrencyBody": MessageLookupByLibrary.simpleMessage(
      "내용: 지연 테스트에서 동시에 측정하는 노드 수. 기본값: 최대. 테스트 중 연결이 흔들리면 낮추세요. 테스트에만 영향을 줍니다.",
    ),
    "guideConcurrencyTitle": MessageLookupByLibrary.simpleMessage("동시 실행 제한"),
    "guideDelayAnimationBody": MessageLookupByLibrary.simpleMessage(
      "내용: 테스트 중 지연 숫자 애니메이션. 기본값: 펄스, 동기화. 시각 효과일 뿐입니다.",
    ),
    "guideDelayAnimationTitle": MessageLookupByLibrary.simpleMessage(
      "지연 애니메이션",
    ),
    "guideHistoryHealthBody": MessageLookupByLibrary.simpleMessage(
      "내용: 내 지연 테스트 결과를 7일간 보관해 노드별 건강 점수·가용률·중앙값 지연으로 요약합니다. 노드를 누르면 추이를 볼 수 있습니다. 점수에는 최소 3회 테스트가 필요합니다. 기록은 기기 안에만 있으며 업로드되지 않습니다.상세에는 A–F 등급, 감점 내역, p90과 안정성, 현재 출구 도달성도 표시됩니다. 처리량은 수동 속도 테스트에서만 측정합니다. 스마트 인수(기본 꺼짐)를 켜면 자동 그룹이 건강도로 선택하고 민감도는 둔감/균형/민감 3단계입니다. 네트워크별 분리는 집 Wi-Fi와 모바일 기록을 나눕니다.",
    ),
    "guideHistoryHealthTitle": MessageLookupByLibrary.simpleMessage("기록 건강도"),
    "guideIconBody": MessageLookupByLibrary.simpleMessage(
      "내용: 이름 패턴으로 그룹에 아이콘을 지정합니다. 기본값: 내장 규칙. 시각 효과일 뿐입니다.",
    ),
    "guideIconTitle": MessageLookupByLibrary.simpleMessage("아이콘 설정"),
    "guideIntervalBody": MessageLookupByLibrary.simpleMessage(
      "내용: 자동 선택 그룹이 백그라운드에서 다시 테스트하는 간격. 기본값: 각 그룹 설정(생성 그룹은 3분). 짧을수록 반응이 빠르지만 데이터와 배터리를 더 씁니다. 체인 입구/출구 자동 그룹에는 보호 하한이 항상 남습니다.",
    ),
    "guideIntervalTitle": MessageLookupByLibrary.simpleMessage("테스트 간격"),
    "guideNodeExclusionBody": MessageLookupByLibrary.simpleMessage(
      "내용: 이름이 이 패턴과 일치하는 노드를 모든 그룹에서 제거합니다. 기본값: 비어 있음(제외 없음). 쓰지 않을 노드가 있을 때만 바꾸세요. 비게 된 그룹은 직접 연결 대신 트래픽을 거부합니다.",
    ),
    "guideNodeExclusionTitle": MessageLookupByLibrary.simpleMessage("노드 제외"),
    "guidePrivacyModeBody": MessageLookupByLibrary.simpleMessage(
      "내용: 화면에 표시되는 구독·노드·그룹 이름, 도메인, IP, 출구 도시, 계정 식별자를 한 번에 가려 스크린샷이나 화면 공유로 새지 않게 합니다. 기본값은 꺼짐입니다. 표시만 가리며 연결·저장된 설정·기기 내 진단은 실제 값 그대로이고, 끄면 원래대로 돌아옵니다. 켜진 동안 배너가 보입니다. 앱을 다시 시작하면 자동으로 꺼집니다.단축 진입: 홈 제목을 길게 누르면(데스크톱에서는 우클릭) 개인정보 모드에 들어갑니다. 종료는 상단 배너를 누르세요. 켜진 상태에서 다시 길게 눌러도 꺼지지 않습니다.",
    ),
    "guidePrivacyModeTitle": MessageLookupByLibrary.simpleMessage("개인정보 모드"),
    "guideRecordHealthBody": MessageLookupByLibrary.simpleMessage(
      "내용: 테스트 결과 저장을 시작하는 스위치. 기본값: 꺼짐(아무것도 기록하지 않음). 켠 시점부터 수동·그룹·전체·전환 테스트를 기록합니다. 끄면 기록은 멈추지만 기존 기록은 지우거나 7일이 지날 때까지 남습니다.끄면 기록된 기록도 삭제되어 데이터가 남지 않습니다.",
    ),
    "guideRecordHealthTitle": MessageLookupByLibrary.simpleMessage("지연 기록 저장"),
    "guideRuleTargetsBody": MessageLookupByLibrary.simpleMessage(
      "연결에서 규칙을 추가할 때 각 대상의 결과: 직접 연결은 프록시를 거치지 않습니다(국내·사설망·테일넷은 기본값이 직접 연결이며, 국내로 판정되지 않은 대상은 실제 주소가 노출되므로 경고 확인이 필요합니다). 거부는 대상을 완전히 차단합니다. 정책 그룹은 트래픽을 그 그룹에 맡깁니다. 기본 선택은 절대 GLOBAL이 아닙니다: 국내는 직접 연결, 그 외에는 해당 연결이 현재 닿은 그룹, 없으면 기본 프록시 그룹입니다.",
    ),
    "guideTimeoutBody": MessageLookupByLibrary.simpleMessage(
      "내용: 이 시간 안에 응답하지 않는 노드는 실패로 봅니다. 기본값: 5초. 빠르게 측정하려면 줄이고, 느리지만 쓸 수 있는 노드가 계속 타임아웃이면 늘리세요.",
    ),
    "guideTimeoutTitle": MessageLookupByLibrary.simpleMessage("타임아웃"),
    "guideToleranceBody": MessageLookupByLibrary.simpleMessage(
      "내용: 다른 노드가 현재보다 이보다 더 빠를 때만 자동 그룹이 전환합니다. 기본값: 각 그룹 설정(생성 그룹은 200ms). 작을수록 가장 빠른 노드를 쫓고, 클수록 안정적입니다. 체인 입구/출구에는 200ms 하한이 남습니다.",
    ),
    "guideToleranceTitle": MessageLookupByLibrary.simpleMessage("지연 허용치"),
    "guideWeakNetworkBody": MessageLookupByLibrary.simpleMessage(
      "목적: 물리적으로 약한 링크에서도 부드럽게 유지하는 것입니다 — 지하철, 터널, 지하실, 고속철도에서의 신호 감쇠, Wi-Fi와 셀룰러 간 전환, 기지국 간 핸드오버, 5G/4G 강등과 복귀, IP 변경, 간헐적 끊김, 높은 지연·지터·패킷 손실. 스트림이 끊기지 않고, 멈춤은 짧게, 터널이나 전환 후에는 수동 재연결 없이 수 초 내 복구됩니다. 기본 켜짐이며, 좋은 네트워크에서는 아무것도 바뀌지 않습니다.\n\n전환 시 동작: 짧은 끊김 후 같은 네트워크로 돌아오면(터널 진입/탈출, 신호가 잠시 사라진 경우) 연결과 DNS 캐시를 유지하고 재전송으로 연결이 스스로 이어집니다. 현재 노드는 미리 예열합니다. 진짜 전환(Wi-Fi에서 셀룰러로, 너무 긴 끊김)에서는 오래된 연결을 즉시 닫고 DNS를 비우며 새 경로를 예열해 수 초 내 복구합니다. 신호 경계에서 전환이 너무 잦으면 매번 끊지 않고 안정될 때까지 버팁니다.\n\n약한 동안에는 또한: 통신사가 유휴 연결을 끊지 않도록 킵얼라이브를 더 자주 보내고, 지터로 좋은 노드를 잘못 죽이거나 오가지 않도록 속도 판정을 넓히며, 패킷 손실 속에서도 성공할 수 있도록 DNS에 충분한 시간을 주고 캐시를 유지하고, UDP 노드가 모두 실패하고 TCP 노드가 정상이면 UDP 제한으로 판단해 자동 그룹에서 TCP 계열 노드를 우선합니다. 판단은 전환/끊김 이벤트와 여러 노드가 동시에 나빠지는 징후에서 오며, 노드 하나가 죽은 것으로는 발동하지 않습니다.\n\n수동으로 설정한 간격·허용 오차·타임아웃과 수동 선택 노드는 건드리지 않습니다. 자동 조정을 원하지 않으면 끌 수 있으며, 끄면 전환 처리가 기존 동작으로 돌아갑니다.",
    ),
    "guideWeakNetworkTitle": MessageLookupByLibrary.simpleMessage("약한 네트워크 적응"),
    "harmonyFont": MessageLookupByLibrary.simpleMessage("글꼴 복구"),
    "harmonyFontDesc": MessageLookupByLibrary.simpleMessage(
      "표시 이상 해결을 위해 내장 글꼴 사용",
    ),
    "hasCacheChange": MessageLookupByLibrary.simpleMessage("수정 사항을 캐시하시겠습니까?"),
    "health": MessageLookupByLibrary.simpleMessage("건강도"),
    "healthAvailability": MessageLookupByLibrary.simpleMessage("가용률"),
    "healthCheckTimeout": MessageLookupByLibrary.simpleMessage("타임아웃 시간"),
    "healthCheckTimeoutDesc": MessageLookupByLibrary.simpleMessage(
      "노드 상태 점검 타임아웃 시간",
    ),
    "healthDeductionLine": m41,
    "healthDeductions": MessageLookupByLibrary.simpleMessage("감점 내역"),
    "healthExcellent": MessageLookupByLibrary.simpleMessage("우수"),
    "healthFair": MessageLookupByLibrary.simpleMessage("보통"),
    "healthGrade": m42,
    "healthInsufficient": MessageLookupByLibrary.simpleMessage("데이터 부족"),
    "healthLatencyDim": MessageLookupByLibrary.simpleMessage("일반 지연"),
    "healthMedian": MessageLookupByLibrary.simpleMessage("중앙값 지연"),
    "healthPoor": MessageLookupByLibrary.simpleMessage("나쁨"),
    "healthReachability": MessageLookupByLibrary.simpleMessage("현재 출구 도달성"),
    "healthReachabilityLine": m43,
    "healthReachabilityNone": MessageLookupByLibrary.simpleMessage(
      "현재 출구에 대해 아직 판정이 나온 해제 검사가 없습니다. 이는 검사 시점의 출구에 대한 것으로, 특정 노드가 아닙니다.",
    ),
    "healthSamples": m44,
    "healthScore": MessageLookupByLibrary.simpleMessage("건강 점수"),
    "healthScored": m45,
    "healthSettings": MessageLookupByLibrary.simpleMessage("건강도 설정"),
    "healthSort": MessageLookupByLibrary.simpleMessage("건강도순 정렬"),
    "healthStability": MessageLookupByLibrary.simpleMessage("안정성"),
    "healthThroughputNote": MessageLookupByLibrary.simpleMessage(
      "처리량은 수동 속도 테스트에서만 측정하며 자동으로 실행되지 않습니다. 자동 전환은 기존 자동 그룹 안에서만 일어나고 수동 선택을 덮지 않습니다.",
    ),
    "heapObjects": MessageLookupByLibrary.simpleMessage("힙 객체"),
    "hideTimeoutProxies": MessageLookupByLibrary.simpleMessage("사용 불가 노드 숨기기"),
    "highPriority": MessageLookupByLibrary.simpleMessage("높은 우선순위"),
    "highPriorityDesc": MessageLookupByLibrary.simpleMessage(
      "메인 프로세스 및 코어 프로세스 우선순위 상향",
    ),
    "highRefreshRate": MessageLookupByLibrary.simpleMessage("고주사율"),
    "highRefreshRateDesc": MessageLookupByLibrary.simpleMessage(
      "최대 주사율 지원 활성화",
    ),
    "historyEntries": MessageLookupByLibrary.simpleMessage("로그/요청 기록"),
    "historyHealth": MessageLookupByLibrary.simpleMessage("기록 건강도"),
    "hitCount": m46,
    "homeBandOpacity": MessageLookupByLibrary.simpleMessage("패널 불투명도"),
    "homeClear": MessageLookupByLibrary.simpleMessage("지우기"),
    "homeCustomBackground": MessageLookupByLibrary.simpleMessage("사용자 지정 배경"),
    "homeDownloadLabel": MessageLookupByLibrary.simpleMessage("하향 속도"),
    "homeDurationLabel": MessageLookupByLibrary.simpleMessage("연결 시간"),
    "homeFollowDefault": MessageLookupByLibrary.simpleMessage("기본값"),
    "homeFontScale": MessageLookupByLibrary.simpleMessage("글자 크기"),
    "homeGroupLabel": MessageLookupByLibrary.simpleMessage("노드 선택"),
    "homeIntranetFootnote": MessageLookupByLibrary.simpleMessage("절반 가림"),
    "homeLabelColor": MessageLookupByLibrary.simpleMessage("글자 색상"),
    "homeLayoutSettings": MessageLookupByLibrary.simpleMessage("레이아웃 설정"),
    "homeMemoryFootnote": MessageLookupByLibrary.simpleMessage("코어 사용량"),
    "homeModeLabel": MessageLookupByLibrary.simpleMessage("실행 모드"),
    "homeModuleSpacing": MessageLookupByLibrary.simpleMessage("모듈 간격"),
    "homePickImage": MessageLookupByLibrary.simpleMessage("이미지 선택"),
    "homePowerHint": MessageLookupByLibrary.simpleMessage("길게 눌러 코어 재시작"),
    "homeResetItem": MessageLookupByLibrary.simpleMessage("초기화"),
    "homeSloganHint": MessageLookupByLibrary.simpleMessage(
      "Angela Mihomo와 즐거운 시간 보내세요",
    ),
    "homeStatusLabel": MessageLookupByLibrary.simpleMessage("연결 상태"),
    "homeSubscriptionLabel": MessageLookupByLibrary.simpleMessage("현재 구독"),
    "homeSwitchOff": MessageLookupByLibrary.simpleMessage("끔"),
    "homeSwitchOn": MessageLookupByLibrary.simpleMessage("켬"),
    "homeTrackWidth": MessageLookupByLibrary.simpleMessage("트랙 너비"),
    "homeUploadLabel": MessageLookupByLibrary.simpleMessage("상향 속도"),
    "homeZodiacLabel": MessageLookupByLibrary.simpleMessage("테마"),
    "host": MessageLookupByLibrary.simpleMessage("호스트"),
    "hostsDesc": MessageLookupByLibrary.simpleMessage("현재 프로필 Hosts 추가"),
    "hotReload": MessageLookupByLibrary.simpleMessage("핫 리로드"),
    "hotReloadDesc": MessageLookupByLibrary.simpleMessage(
      "코어를 계속 실행하여 프로필을 더 빠르게 전환",
    ),
    "hotkeyConflict": MessageLookupByLibrary.simpleMessage("단축키 충돌"),
    "hotkeyManagement": MessageLookupByLibrary.simpleMessage("단축키 관리"),
    "hotkeyManagementDesc": MessageLookupByLibrary.simpleMessage(
      "키보드로 애플리케이션 제어",
    ),
    "hourGlass": MessageLookupByLibrary.simpleMessage("모래시계"),
    "hours": m47,
    "httpPortSniffer": MessageLookupByLibrary.simpleMessage("HTTP 포트 스니핑"),
    "icmpForwarding": MessageLookupByLibrary.simpleMessage("ICMP 포워딩"),
    "icmpForwardingDesc": MessageLookupByLibrary.simpleMessage(
      "활성화 시 ICMP Ping 지원",
    ),
    "icon": MessageLookupByLibrary.simpleMessage("아이콘"),
    "iconConfiguration": MessageLookupByLibrary.simpleMessage("아이콘 설정"),
    "iconConfigurationDesc": MessageLookupByLibrary.simpleMessage(
      "프록시 그룹 ICON 아이콘 사용자 지정",
    ),
    "iconCount": m48,
    "iconSets": MessageLookupByLibrary.simpleMessage("아이콘 세트"),
    "iconStyle": MessageLookupByLibrary.simpleMessage("아이콘 스타일"),
    "iconUrl": MessageLookupByLibrary.simpleMessage("아이콘 URL"),
    "import": MessageLookupByLibrary.simpleMessage("가져오기"),
    "importFailed": MessageLookupByLibrary.simpleMessage(
      "가져오기에 실패했습니다. 내용이 완전하고 지원하는 형식인지 확인한 뒤 다시 시도하세요.",
    ),
    "importFile": MessageLookupByLibrary.simpleMessage("파일에서 가져오기"),
    "importFromCode": MessageLookupByLibrary.simpleMessage("코드로 가져오기"),
    "importFromURL": MessageLookupByLibrary.simpleMessage("URL에서 가져오기"),
    "importUrl": MessageLookupByLibrary.simpleMessage("URL에서 가져오기"),
    "inUse": MessageLookupByLibrary.simpleMessage("현재 사용"),
    "inbound": MessageLookupByLibrary.simpleMessage("인바운드"),
    "inboundWithUser": m49,
    "independentNodes": MessageLookupByLibrary.simpleMessage("독립 노드"),
    "infiniteTime": MessageLookupByLibrary.simpleMessage("무제한"),
    "init": MessageLookupByLibrary.simpleMessage("초기화"),
    "injectNode": MessageLookupByLibrary.simpleMessage("이 구성에 주입"),
    "injectNodeDesc": MessageLookupByLibrary.simpleMessage(
      "비관리 모드에서는 현재 구성에만 적용됩니다",
    ),
    "injectNodeEmpty": MessageLookupByLibrary.simpleMessage(
      "현재 구성이 로드된 후 프록시 그룹을 선택할 수 있습니다",
    ),
    "inputCorrectHotkey": MessageLookupByLibrary.simpleMessage(
      "올바른 단축키를 입력하세요",
    ),
    "installTime": MessageLookupByLibrary.simpleMessage("설치 시간"),
    "intelligentSelected": MessageLookupByLibrary.simpleMessage("스마트 선택"),
    "internalTraffic": MessageLookupByLibrary.simpleMessage("내부 트래픽"),
    "internet": MessageLookupByLibrary.simpleMessage("인터넷"),
    "interval": MessageLookupByLibrary.simpleMessage("간격"),
    "intranetAndGateway": MessageLookupByLibrary.simpleMessage("LAN 및 게이트웨이"),
    "intranetIP": MessageLookupByLibrary.simpleMessage("내부 IP"),
    "invalidIconSet": MessageLookupByLibrary.simpleMessage("올바른 아이콘 세트가 아닙니다"),
    "invalidIpFormat": MessageLookupByLibrary.simpleMessage(
      "IP 또는 CIDR 형식이 올바르지 않습니다. 192.168.1.1 같은 주소나 192.168.1.0/24 같은 범위를 입력하세요.",
    ),
    "invalidUrl": MessageLookupByLibrary.simpleMessage(
      "잘못된 URL입니다. 완전한 http:// 또는 https:// 주소를 입력하세요.",
    ),
    "ipAddress": MessageLookupByLibrary.simpleMessage("IP 주소"),
    "ipClickBehavior": MessageLookupByLibrary.simpleMessage("표시 전환"),
    "ipLookup": MessageLookupByLibrary.simpleMessage("IP 조회"),
    "ipLookupDesc": MessageLookupByLibrary.simpleMessage(
      "현재 출구 IP가 어느 도시, 어느 사업자인지 보여줍니다. 임의의 IP나 도메인도 조회할 수 있습니다",
    ),
    "ipLookupDescShort": MessageLookupByLibrary.simpleMessage(
      "출구 IP나 임의 주소 조회",
    ),
    "ipLookupDomesticExit": MessageLookupByLibrary.simpleMessage("국내 로컬 IP"),
    "ipLookupHint": MessageLookupByLibrary.simpleMessage("IP 또는 도메인"),
    "ipLookupInvalid": MessageLookupByLibrary.simpleMessage(
      "올바른 IP 또는 도메인을 입력하세요",
    ),
    "ipLookupLocal": MessageLookupByLibrary.simpleMessage("로컬 네트워크"),
    "ipLookupMine": MessageLookupByLibrary.simpleMessage("내 IP"),
    "ipLookupProxyExit": MessageLookupByLibrary.simpleMessage("기본 노드 IP"),
    "ipLookupResolveFailed": MessageLookupByLibrary.simpleMessage(
      "이 도메인을 확인할 수 없습니다",
    ),
    "ipLookupResult": MessageLookupByLibrary.simpleMessage("조회 결과"),
    "ipPrivacyProtection": MessageLookupByLibrary.simpleMessage("IP 표시 숨기기"),
    "ipQueryFailed": MessageLookupByLibrary.simpleMessage(
      "조회에 실패했습니다. 네트워크를 확인한 뒤 다시 시도하세요.",
    ),
    "ipRiskAlert": MessageLookupByLibrary.simpleMessage("IP 위험 알림"),
    "ipRiskAmountHigh": MessageLookupByLibrary.simpleMessage("많음"),
    "ipRiskAmountLow": MessageLookupByLibrary.simpleMessage("적음"),
    "ipRiskAmountMedium": MessageLookupByLibrary.simpleMessage("보통"),
    "ipRiskAnonymousVpn": MessageLookupByLibrary.simpleMessage("익명 VPN"),
    "ipRiskBlacklist": MessageLookupByLibrary.simpleMessage("블랙리스트 등록"),
    "ipRiskCheck": MessageLookupByLibrary.simpleMessage("IP 순도 확인"),
    "ipRiskCommercialServer": MessageLookupByLibrary.simpleMessage("상업용 서버"),
    "ipRiskDatacenter": MessageLookupByLibrary.simpleMessage("데이터 센터"),
    "ipRiskDisclosure": MessageLookupByLibrary.simpleMessage(
      "켜면 현재 출구 IP를 제3자 서비스 Scamalytics로 보내 위험 점수를 조회합니다. 꺼져 있는 동안은 아무것도 전송되지 않습니다.",
    ),
    "ipRiskHigh": MessageLookupByLibrary.simpleMessage("높은 위험"),
    "ipRiskHint": MessageLookupByLibrary.simpleMessage("조회할 IP 입력"),
    "ipRiskHomeBroadband": MessageLookupByLibrary.simpleMessage("프리미엄 주거용 IP"),
    "ipRiskHostingOrProxy": MessageLookupByLibrary.simpleMessage("호스팅 또는 프록시"),
    "ipRiskHostname": MessageLookupByLibrary.simpleMessage("호스트 이름"),
    "ipRiskInvalid": MessageLookupByLibrary.simpleMessage("유효한 공인 IP를 입력하세요"),
    "ipRiskLow": MessageLookupByLibrary.simpleMessage("낮은 위험"),
    "ipRiskMedium": MessageLookupByLibrary.simpleMessage("중간 위험"),
    "ipRiskNoteAmount": MessageLookupByLibrary.simpleMessage("관측된 트래픽"),
    "ipRiskNoteAmountIsp": MessageLookupByLibrary.simpleMessage("사업자 트래픽"),
    "ipRiskNoteConnection": MessageLookupByLibrary.simpleMessage("연결 유형"),
    "ipRiskNoteDirect": m50,
    "ipRiskNoteFootnote": MessageLookupByLibrary.simpleMessage(
      "이 평가는 웹 트래픽만을 대상으로 하며, 다른 트래픽의 위험도는 다를 수 있습니다.",
    ),
    "ipRiskNoteGeneric": MessageLookupByLibrary.simpleMessage(
      "사기 점수(0–100)는 이 IP의 웹 트래픽 중 Scamalytics가 사기로 의심하는 비율을 나타냅니다.",
    ),
    "ipRiskNoteIndirect": m51,
    "ipRiskNoteOwner": MessageLookupByLibrary.simpleMessage("소유자"),
    "ipRiskNoteProxying": MessageLookupByLibrary.simpleMessage(
      "다른 지역의 트래픽을 중계하고 있을 수 있으며, 실제 사용자는 어디에나 있을 수 있습니다",
    ),
    "ipRiskNoteShare": MessageLookupByLibrary.simpleMessage("사기 의심"),
    "ipRiskNoteTitle": MessageLookupByLibrary.simpleMessage("사기 점수 안내"),
    "ipRiskNoteWarningHigh": MessageLookupByLibrary.simpleMessage(
      "이 IP의 웹 트래픽은 사기범의 활동일 가능성이 높습니다.",
    ),
    "ipRiskNoteWarningVeryHigh": MessageLookupByLibrary.simpleMessage(
      "이 IP의 웹 트래픽은 사기범의 활동일 가능성이 매우 높습니다.",
    ),
    "ipRiskParseFailed": MessageLookupByLibrary.simpleMessage(
      "위험 결과를 읽지 못했습니다. 잠시 후 다시 시도하세요.",
    ),
    "ipRiskProxyType": MessageLookupByLibrary.simpleMessage("프록시 유형"),
    "ipRiskPublicProxy": MessageLookupByLibrary.simpleMessage("공개 프록시"),
    "ipRiskResidentialProxy": MessageLookupByLibrary.simpleMessage("주거용 프록시"),
    "ipRiskScore": MessageLookupByLibrary.simpleMessage("사기 점수"),
    "ipRiskSearchRobot": MessageLookupByLibrary.simpleMessage("검색 엔진 크롤러"),
    "ipRiskServer": MessageLookupByLibrary.simpleMessage("서버"),
    "ipRiskShareAlmostAll": MessageLookupByLibrary.simpleMessage("거의 전부"),
    "ipRiskShareLittle": MessageLookupByLibrary.simpleMessage("거의 없음"),
    "ipRiskShareSome": MessageLookupByLibrary.simpleMessage("일부"),
    "ipRiskSource": MessageLookupByLibrary.simpleMessage("데이터 출처"),
    "ipRiskTorExit": MessageLookupByLibrary.simpleMessage("Tor 출구 노드"),
    "ipRiskVeryHigh": MessageLookupByLibrary.simpleMessage("매우 높은 위험"),
    "ipRiskWebProxy": MessageLookupByLibrary.simpleMessage("웹 프록시"),
    "ipcidr": MessageLookupByLibrary.simpleMessage("IP / 서브넷 마스크"),
    "iperfAddressHint": MessageLookupByLibrary.simpleMessage(
      "서버 주소 (예: 192.168.1.5)",
    ),
    "iperfAddressRequired": MessageLookupByLibrary.simpleMessage(
      "서버 주소를 입력하세요",
    ),
    "iperfAddresses": MessageLookupByLibrary.simpleMessage("이 기기 주소"),
    "iperfBandwidth": MessageLookupByLibrary.simpleMessage("전송 속도"),
    "iperfBidir": MessageLookupByLibrary.simpleMessage("양방향"),
    "iperfClient": MessageLookupByLibrary.simpleMessage("클라이언트"),
    "iperfCommands": MessageLookupByLibrary.simpleMessage("iperf3 명령"),
    "iperfConnecting": MessageLookupByLibrary.simpleMessage("연결 중…"),
    "iperfDirection": MessageLookupByLibrary.simpleMessage("방향"),
    "iperfDone": MessageLookupByLibrary.simpleMessage("테스트 완료"),
    "iperfDuration": MessageLookupByLibrary.simpleMessage("시간"),
    "iperfErrorBusy": MessageLookupByLibrary.simpleMessage(
      "서버가 다른 테스트를 진행 중입니다. 잠시 후 다시 시도하세요",
    ),
    "iperfErrorInterrupted": MessageLookupByLibrary.simpleMessage(
      "테스트가 중단되었습니다",
    ),
    "iperfErrorListen": MessageLookupByLibrary.simpleMessage(
      "서버를 시작할 수 없습니다. 다른 앱이 이 포트를 사용 중이지 않은지 확인하거나 다른 포트를 선택한 뒤 다시 시도하세요.",
    ),
    "iperfErrorPortInUse": m52,
    "iperfErrorProtocol": MessageLookupByLibrary.simpleMessage(
      "응답이 올바르지 않습니다. 상대가 iPerf3 서버가 아닐 수 있습니다",
    ),
    "iperfErrorRefused": MessageLookupByLibrary.simpleMessage(
      "연결이 거부되었습니다. 상대 기기에서 iPerf3 서버가 실행 중인지 확인하세요",
    ),
    "iperfErrorServer": m53,
    "iperfErrorTimeout": MessageLookupByLibrary.simpleMessage(
      "연결 시간이 초과되었습니다. 주소와 네트워크를 확인하세요",
    ),
    "iperfErrorUdp": MessageLookupByLibrary.simpleMessage(
      "UDP 핸드셰이크에 실패했습니다. 방화벽에 차단되었을 수 있습니다",
    ),
    "iperfErrorUnreachable": MessageLookupByLibrary.simpleMessage(
      "서버에 연결할 수 없습니다",
    ),
    "iperfFirewallTip": MessageLookupByLibrary.simpleMessage(
      "다른 기기에서 연결할 수 없다면 시스템 방화벽에서 AngelaMihomo 코어의 수신 연결을 허용하세요.",
    ),
    "iperfLostPackets": m54,
    "iperfNoAddress": MessageLookupByLibrary.simpleMessage(
      "LAN 주소를 찾을 수 없습니다. Wi-Fi 또는 유선 네트워크 연결을 확인하세요",
    ),
    "iperfParallel": MessageLookupByLibrary.simpleMessage("병렬"),
    "iperfPeer": MessageLookupByLibrary.simpleMessage("상대"),
    "iperfPort": MessageLookupByLibrary.simpleMessage("포트"),
    "iperfPortInvalid": MessageLookupByLibrary.simpleMessage(
      "1–65535 사이의 포트를 입력하세요",
    ),
    "iperfProtocol": MessageLookupByLibrary.simpleMessage("프로토콜"),
    "iperfReady": MessageLookupByLibrary.simpleMessage(
      "서버 주소를 입력하거나 QR 코드를 스캔해 시작하세요",
    ),
    "iperfReceive": MessageLookupByLibrary.simpleMessage("수신"),
    "iperfResult": MessageLookupByLibrary.simpleMessage("테스트 결과"),
    "iperfRetest": MessageLookupByLibrary.simpleMessage("다시 테스트"),
    "iperfRetransmits": MessageLookupByLibrary.simpleMessage("재전송"),
    "iperfRtt": MessageLookupByLibrary.simpleMessage("왕복 지연"),
    "iperfRunning": MessageLookupByLibrary.simpleMessage("테스트 중"),
    "iperfScan": MessageLookupByLibrary.simpleMessage("스캔하여 연결"),
    "iperfScanHint": MessageLookupByLibrary.simpleMessage(
      "다른 기기의 Angela Mihomo로 스캔하면 바로 연결됩니다",
    ),
    "iperfScanInvalid": MessageLookupByLibrary.simpleMessage(
      "iPerf3 연결 QR 코드가 아닙니다",
    ),
    "iperfScanned": m55,
    "iperfSeconds": m56,
    "iperfSend": MessageLookupByLibrary.simpleMessage("송신"),
    "iperfServer": MessageLookupByLibrary.simpleMessage("서버"),
    "iperfServerListening": m57,
    "iperfServerOff": MessageLookupByLibrary.simpleMessage("서버가 실행 중이 아닙니다"),
    "iperfServerOffHint": MessageLookupByLibrary.simpleMessage(
      "시작하면 다른 기기에서 QR 코드를 스캔하거나 이 기기의 주소를 입력해 연결할 수 있습니다",
    ),
    "iperfServerStart": MessageLookupByLibrary.simpleMessage("서버 시작"),
    "iperfServerStop": MessageLookupByLibrary.simpleMessage("서버 중지"),
    "iperfServerTip": MessageLookupByLibrary.simpleMessage(
      "서버는 이 페이지가 열려 있을 때만 실행되며 나가면 자동으로 중지됩니다. 실행 중에는 화면이 꺼지지 않습니다.",
    ),
    "iperfStart": MessageLookupByLibrary.simpleMessage("테스트 시작"),
    "iperfStopFailed": MessageLookupByLibrary.simpleMessage(
      "iperf 서버를 중지하지 못했습니다. 포트가 여전히 사용 중일 수 있습니다",
    ),
    "iperfStreams": m58,
    "iperfTest": MessageLookupByLibrary.simpleMessage("iPerf3 도구"),
    "iperfTestDesc": MessageLookupByLibrary.simpleMessage(
      "두 기기 사이의 실제 속도를 측정합니다. 예: LAN에서 폰과 PC 사이 속도(iperf3 호환)",
    ),
    "iperfTestDescShort": MessageLookupByLibrary.simpleMessage(
      "두 기기 사이의 실제 속도 측정",
    ),
    "iperfThroughput": MessageLookupByLibrary.simpleMessage("처리량"),
    "iperfTransferred": MessageLookupByLibrary.simpleMessage("전송량"),
    "iperfUdpUnavailable": MessageLookupByLibrary.simpleMessage(
      "UDP 포트가 사용 중이어서 TCP 테스트만 가능합니다.",
    ),
    "iperfWaiting": MessageLookupByLibrary.simpleMessage("클라이언트 연결 대기 중"),
    "ipv6Desc": MessageLookupByLibrary.simpleMessage("활성화 시 IPv6 트래픽 수신 허용"),
    "ipv6InboundDesc": MessageLookupByLibrary.simpleMessage("IPv6 인바운드 허용"),
    "isp": MessageLookupByLibrary.simpleMessage("통신사"),
    "itemsCount": m59,
    "joinGroups": MessageLookupByLibrary.simpleMessage("프록시 그룹에 추가"),
    "just": MessageLookupByLibrary.simpleMessage("방금 전"),
    "keepAliveIntervalDesc": MessageLookupByLibrary.simpleMessage(
      "TCP Keep-Alive 간격",
    ),
    "keepDockIcon": MessageLookupByLibrary.simpleMessage("Dock에 고정"),
    "keepDockIconDesc": MessageLookupByLibrary.simpleMessage("Dock에 앱 아이콘 유지"),
    "key": MessageLookupByLibrary.simpleMessage("키"),
    "lanSharing": MessageLookupByLibrary.simpleMessage("LAN 공유"),
    "landingNode": MessageLookupByLibrary.simpleMessage("랜딩 노드"),
    "landingNodeDesc": MessageLookupByLibrary.simpleMessage(
      "선택한 전치 프록시를 거쳐 연결되며 선택한 프록시 그룹에 추가됩니다",
    ),
    "language": MessageLookupByLibrary.simpleMessage("언어"),
    "largeRuleSetTip": MessageLookupByLibrary.simpleMessage(
      "큰 규칙 세트는 더 많은 메모리를 사용합니다",
    ),
    "lastEdit": MessageLookupByLibrary.simpleMessage("마지막 수정"),
    "lastGenerated": MessageLookupByLibrary.simpleMessage("마지막 생성"),
    "layout": MessageLookupByLibrary.simpleMessage("레이아웃"),
    "leftClickBehavior": MessageLookupByLibrary.simpleMessage("좌클릭"),
    "legacyBackupCredentialsWarning": MessageLookupByLibrary.simpleMessage(
      "이 백업은 이전 버전에서 만든 것입니다. 포함된 WebDAV 자격 증명은 가볍게 난독화만 되었을 뿐 실제로 암호화되지 않았으므로 백업 파일을 읽을 수 있는 사람은 누구나 복원할 수 있습니다. 이전 백업 파일은 평문 비밀번호처럼 취급하여 비공개로 보관하거나 삭제하고, 이전 백업을 공유한 적이 있다면 WebDAV 비밀번호를 변경하세요.",
    ),
    "light": MessageLookupByLibrary.simpleMessage("라이트"),
    "limitedUnlock": MessageLookupByLibrary.simpleMessage("오리지널만"),
    "lineWrap": MessageLookupByLibrary.simpleMessage("자동 줄바꿈"),
    "linkOpenFailed": MessageLookupByLibrary.simpleMessage(
      "링크를 열 수 없습니다. 복사해서 브라우저에서 여세요.",
    ),
    "listEmptyDesc": MessageLookupByLibrary.simpleMessage(
      "목록이 비어 있습니다. 오른쪽 아래 + 를 눌러 추가하세요.",
    ),
    "listen": MessageLookupByLibrary.simpleMessage("수신"),
    "liveConnections": MessageLookupByLibrary.simpleMessage("활성 연결"),
    "liveHeap": MessageLookupByLibrary.simpleMessage("라이브 힙"),
    "loadingFailed": MessageLookupByLibrary.simpleMessage(
      "불러오지 못했습니다. 다시 시도해 주세요.",
    ),
    "loadingTimedOut": MessageLookupByLibrary.simpleMessage(
      "불러오기가 시간 초과됐습니다. 연결을 확인하고 다시 시도하세요.",
    ),
    "local": MessageLookupByLibrary.simpleMessage("로컬"),
    "localBackupDesc": MessageLookupByLibrary.simpleMessage("로컬 파일로 데이터 백업"),
    "localFile": MessageLookupByLibrary.simpleMessage("로컬 파일"),
    "localPing": MessageLookupByLibrary.simpleMessage("로컬 Ping"),
    "localPingAverage": MessageLookupByLibrary.simpleMessage("평균 지연"),
    "localPingBytes": m60,
    "localPingClosed": MessageLookupByLibrary.simpleMessage("포트 닫힘"),
    "localPingCount": MessageLookupByLibrary.simpleMessage("횟수"),
    "localPingDesc": MessageLookupByLibrary.simpleMessage(
      "프록시를 거치지 않고 주소의 응답 여부, 지연, 패킷 손실을 직접 측정합니다",
    ),
    "localPingDescShort": MessageLookupByLibrary.simpleMessage(
      "직접 지연과 패킷 손실 측정",
    ),
    "localPingDone": MessageLookupByLibrary.simpleMessage("Ping 완료"),
    "localPingErrorDenied": MessageLookupByLibrary.simpleMessage(
      "이 시스템에서는 ICMP를 보낼 수 없습니다. TCP 또는 UDP Ping을 사용하세요",
    ),
    "localPingErrorNetwork": MessageLookupByLibrary.simpleMessage(
      "Ping 패킷을 보낼 수 없습니다",
    ),
    "localPingErrorResolve": MessageLookupByLibrary.simpleMessage(
      "도메인을 확인할 수 없습니다",
    ),
    "localPingFailed": MessageLookupByLibrary.simpleMessage(
      "Ping을 보낼 수 없습니다. 네트워크 연결을 확인한 뒤 다시 시도하세요.",
    ),
    "localPingFrom": m61,
    "localPingGateway": MessageLookupByLibrary.simpleMessage("게이트웨이"),
    "localPingListLimit": m62,
    "localPingMax": MessageLookupByLibrary.simpleMessage("최대"),
    "localPingMin": MessageLookupByLibrary.simpleMessage("최소"),
    "localPingReady": MessageLookupByLibrary.simpleMessage("대상을 선택해 시작하세요"),
    "localPingReceived": MessageLookupByLibrary.simpleMessage("받음"),
    "localPingResolving": MessageLookupByLibrary.simpleMessage("확인 중"),
    "localPingResult": MessageLookupByLibrary.simpleMessage("Ping 결과"),
    "localPingRttSummary": m63,
    "localPingRunning": MessageLookupByLibrary.simpleMessage("Ping 중"),
    "localPingSent": MessageLookupByLibrary.simpleMessage("보냄"),
    "localPingSize": MessageLookupByLibrary.simpleMessage("패킷 크기"),
    "localPingStart": MessageLookupByLibrary.simpleMessage("Ping 시작"),
    "localPingStats": m64,
    "localPingSummary": m65,
    "localPingTargetHint": MessageLookupByLibrary.simpleMessage("도메인 또는 IP 주소"),
    "localPingTcpTip": MessageLookupByLibrary.simpleMessage(
      "TCP Ping은 연결 수립 시간을 측정합니다. 연결이 거부되어도 호스트에는 도달한 것입니다",
    ),
    "localPingTimeout": MessageLookupByLibrary.simpleMessage("요청 시간 초과"),
    "localPingUdpTip": MessageLookupByLibrary.simpleMessage(
      "포트 53은 DNS 쿼리를 보내 응답을 기다립니다. 다른 포트는 대부분 응답하지 않으므로 시간 초과가 곧 연결 불가를 뜻하지는 않습니다",
    ),
    "localPingUnreachable": MessageLookupByLibrary.simpleMessage(
      "대상에 도달할 수 없음",
    ),
    "localRecoveryDesc": MessageLookupByLibrary.simpleMessage("파일에서 데이터 복구"),
    "locate": MessageLookupByLibrary.simpleMessage("위치"),
    "lockProxy": MessageLookupByLibrary.simpleMessage("노드 고정"),
    "log": MessageLookupByLibrary.simpleMessage("로그"),
    "logClearFailed": MessageLookupByLibrary.simpleMessage(
      "로그를 완전히 지우지 못해 재시작 후 다시 나타날 수 있습니다",
    ),
    "logLevel": MessageLookupByLibrary.simpleMessage("로그 수준"),
    "logLevelDebugDesc": MessageLookupByLibrary.simpleMessage(
      "디버그 출력을 포함하는 가장 상세한 수준입니다. 문제 해결용입니다.",
    ),
    "logLevelDebugHint": m66,
    "logLevelErrorDesc": MessageLookupByLibrary.simpleMessage("오류만 기록합니다."),
    "logLevelInfoDesc": MessageLookupByLibrary.simpleMessage(
      "일반 실행 기록과 그보다 심각한 항목.",
    ),
    "logLevelSilentDesc": MessageLookupByLibrary.simpleMessage(
      "코어 로그를 전혀 남기지 않습니다.",
    ),
    "logLevelWarningDesc": MessageLookupByLibrary.simpleMessage(
      "경고와 오류만 기록합니다.",
    ),
    "logcat": MessageLookupByLibrary.simpleMessage("로그 캡처"),
    "logcatDesc": MessageLookupByLibrary.simpleMessage("활성화 시 로그 진입점 표시"),
    "logs": MessageLookupByLibrary.simpleMessage("로그"),
    "logsDesc": MessageLookupByLibrary.simpleMessage("캡처된 로그 기록 보기"),
    "logsTest": MessageLookupByLibrary.simpleMessage("로그 테스트"),
    "loopback": MessageLookupByLibrary.simpleMessage("루프백 해제 도구"),
    "loopbackDesc": MessageLookupByLibrary.simpleMessage("UWP 앱 루프백 제한 해제"),
    "loopbackLaunchFailed": MessageLookupByLibrary.simpleMessage(
      "루프백 잠금 해제 도구를 시작하지 못했습니다. 관리자 권한으로 실행한 뒤 다시 시도하세요",
    ),
    "loopbackProtection": MessageLookupByLibrary.simpleMessage("루프백 보호"),
    "loopbackProtectionDesc": MessageLookupByLibrary.simpleMessage(
      "오류로 인한 루프백 트래픽 차단",
    ),
    "loose": MessageLookupByLibrary.simpleMessage("여유있게"),
    "managedBundled": m67,
    "managedMode": MessageLookupByLibrary.simpleMessage("관리 모드"),
    "managedModeDesc": MessageLookupByLibrary.simpleMessage(
      "내장 스크립트로 프록시 그룹과 규칙을 생성합니다. 끄면 구독 원문대로 라우팅합니다",
    ),
    "managedNodeTip": MessageLookupByLibrary.simpleMessage(
      "지역 그룹이 없으면 일반 노드로 사용됩니다.",
    ),
    "managedOptions": MessageLookupByLibrary.simpleMessage("기본 옵션"),
    "managedOptionsDesc": m68,
    "managedRestoreTip": MessageLookupByLibrary.simpleMessage(
      "내장 스크립트로 복원하고 모든 병합 구독을 다시 생성할까요?",
    ),
    "managedVersion": MessageLookupByLibrary.simpleMessage("버전 정보"),
    "manualInput": MessageLookupByLibrary.simpleMessage("수동 입력"),
    "manualRefreshIp": MessageLookupByLibrary.simpleMessage("IP 다시 가져오기"),
    "maximize": MessageLookupByLibrary.simpleMessage("최대화"),
    "mediaBatchAll": MessageLookupByLibrary.simpleMessage("모든 노드"),
    "mediaBatchAllDesc": MessageLookupByLibrary.simpleMessage(
      "DIRECT를 제외한 모든 노드",
    ),
    "mediaBatchGroup": MessageLookupByLibrary.simpleMessage("검사"),
    "mediaBatchNoNodes": MessageLookupByLibrary.simpleMessage("검사할 노드가 없습니다"),
    "mediaBatchScope": MessageLookupByLibrary.simpleMessage("검사 범위 선택"),
    "mediaBatchSummary": m69,
    "mediaBatchTest": MessageLookupByLibrary.simpleMessage("노드 일괄 검사"),
    "mediaUnlock": MessageLookupByLibrary.simpleMessage("스트리밍 잠금 해제"),
    "mediaUnlockColorfulIcons": MessageLookupByLibrary.simpleMessage(
      "기본적으로 컬러 아이콘 표시",
    ),
    "mediaUnlockColorfulIconsDesc": MessageLookupByLibrary.simpleMessage(
      "플랫폼 아이콘을 단색이 아닌 브랜드 색상으로 표시합니다.",
    ),
    "mediaUnlockDisplaySettings": MessageLookupByLibrary.simpleMessage("표시 설정"),
    "mediaUnlockExtraDetails": MessageLookupByLibrary.simpleMessage(
      "IP 상세 정보 더 보기",
    ),
    "mediaUnlockExtraDetailsDesc": MessageLookupByLibrary.simpleMessage(
      "결과에 지역, IP 유형 등 각 플랫폼의 추가 세부 정보를 표시합니다.",
    ),
    "mediaUnlockFailed": MessageLookupByLibrary.simpleMessage("확인 실패"),
    "mediaUnlockMiscSettings": MessageLookupByLibrary.simpleMessage("기타 설정"),
    "mediaUnlockMoreStreamingPlatforms": MessageLookupByLibrary.simpleMessage(
      "더 많은 스트리밍 잠금 해제 항목",
    ),
    "mediaUnlockMoreStreamingPlatformsDesc":
        MessageLookupByLibrary.simpleMessage("일반 플랫폼 외에 확장 스트리밍 목록도 함께 확인합니다."),
    "mediaUnlockPinnedSettingsDesc": MessageLookupByLibrary.simpleMessage(
      "위젯에 최대 3개 항목 고정",
    ),
    "mediaUnlockProxyFailed": MessageLookupByLibrary.simpleMessage(
      "검사 채널을 시작하지 못해 이번에는 검사하지 않았습니다",
    ),
    "mediaUnlockRefreshByCategory": MessageLookupByLibrary.simpleMessage(
      "현재 카테고리를 기반으로 부분 새로고침",
    ),
    "mediaUnlockRefreshByCategoryDesc": MessageLookupByLibrary.simpleMessage(
      "모든 플랫폼을 한 번에 새로고침하지 않고 카테고리별로 새로고침합니다.",
    ),
    "mediaUnlockRefreshOnNodeChange": MessageLookupByLibrary.simpleMessage(
      "노드 변경 시 자동 새로고침",
    ),
    "mediaUnlockRefreshOnNodeChangeDesc": MessageLookupByLibrary.simpleMessage(
      "선택한 노드가 바뀌면 잠금 해제 검사를 자동으로 다시 실행합니다.",
    ),
    "mediaUnlockRunAll": MessageLookupByLibrary.simpleMessage("전체 테스트"),
    "mediaUnlockSelectLimit": MessageLookupByLibrary.simpleMessage(
      "최대 3개 항목까지 선택할 수 있습니다",
    ),
    "mediaUnlockTitle": MessageLookupByLibrary.simpleMessage("스트리밍 잠금 해제"),
    "mediaUnlocked": MessageLookupByLibrary.simpleMessage("잠금 해제됨"),
    "memoryAlreadyOptimal": MessageLookupByLibrary.simpleMessage(
      "메모리가 이미 최적 상태입니다",
    ),
    "memoryAndRuntime": MessageLookupByLibrary.simpleMessage("메모리 및 런타임"),
    "memoryFreed": m70,
    "memoryGcUnknown": MessageLookupByLibrary.simpleMessage(
      "메모리 정리를 실행했지만 결과를 확인하지 못했습니다",
    ),
    "memoryInfo": MessageLookupByLibrary.simpleMessage("메모리 정보"),
    "memoryInfoDesc": MessageLookupByLibrary.simpleMessage(
      "표시되는 메모리 값은 코어 동적 힙 점유량이며, 전체 앱 메모리 통계가 아닙니다 (참고용).",
    ),
    "mergeProfile": MessageLookupByLibrary.simpleMessage("구독 병합"),
    "mergeProfileDesc": MessageLookupByLibrary.simpleMessage(
      "여러 구독을 병합하여 라우팅 설정을 통합 관리합니다",
    ),
    "mergeProfileUnavailable": MessageLookupByLibrary.simpleMessage(
      "병합하려면 프로필이 2개 이상 필요합니다",
    ),
    "merged": MessageLookupByLibrary.simpleMessage("병합됨"),
    "mergedSubscriptionName": m71,
    "messageTest": MessageLookupByLibrary.simpleMessage("메시지 테스트"),
    "messageTestTip": MessageLookupByLibrary.simpleMessage("테스트 메시지입니다."),
    "min": MessageLookupByLibrary.simpleMessage("최소"),
    "minimize": MessageLookupByLibrary.simpleMessage("최소화"),
    "minimizeOnExit": MessageLookupByLibrary.simpleMessage("종료 시 최소화"),
    "minimizeOnExitDesc": MessageLookupByLibrary.simpleMessage("기본 창 닫기 동작 변경"),
    "minutes": m72,
    "mixedPort": MessageLookupByLibrary.simpleMessage("혼합 포트 (Mixed)"),
    "mode": MessageLookupByLibrary.simpleMessage("모드"),
    "modeDirectDesc": MessageLookupByLibrary.simpleMessage(
      "모든 트래픽을 프록시 없이 직접 보냅니다.",
    ),
    "modeExplicitApplyUncertain": m73,
    "modeExplicitNotApplied": MessageLookupByLibrary.simpleMessage(
      "규칙 모드/시스템 명시 규칙이 적용되지 않았습니다: 활성 프로필이 없거나 TUN 준비를 사용할 수 없습니다.",
    ),
    "modeGlobalDesc": MessageLookupByLibrary.simpleMessage(
      "모든 트래픽을 선택한 프록시 그룹으로 보냅니다.",
    ),
    "modeRuleDesc": MessageLookupByLibrary.simpleMessage(
      "규칙으로 분기합니다. 각 연결은 일치한 규칙을 따릅니다.",
    ),
    "monochromeScheme": MessageLookupByLibrary.simpleMessage("모노크롬"),
    "months": m74,
    "more": MessageLookupByLibrary.simpleMessage("더보기"),
    "moreIpInfo": MessageLookupByLibrary.simpleMessage("상세 IP 정보"),
    "mrsCopyRawLink": MessageLookupByLibrary.simpleMessage("GitHub Raw 링크로 복사"),
    "mrsCopyUrl": MessageLookupByLibrary.simpleMessage("URL 복사"),
    "mrsLookup": MessageLookupByLibrary.simpleMessage("MRS 조회"),
    "mrsLookupDesc": MessageLookupByLibrary.simpleMessage(
      "도메인이나 IP를 입력하면 어떤 분기 규칙에 속하는지 보여줍니다. 왜 프록시를 타는지, 직접인지 확인할 수 있습니다",
    ),
    "mrsLookupDescShort": MessageLookupByLibrary.simpleMessage(
      "도메인을 포함하는 규칙 세트 조회",
    ),
    "mrsLookupHint": MessageLookupByLibrary.simpleMessage("도메인 또는 IP"),
    "mrsMissing": MessageLookupByLibrary.simpleMessage(
      "내장 BundleMRS를 찾을 수 없습니다",
    ),
    "mrsNoMatch": MessageLookupByLibrary.simpleMessage("일치하는 규칙 집합이 없습니다"),
    "mrsPrepareFailed": MessageLookupByLibrary.simpleMessage(
      "내장 규칙 세트를 불러오지 못했습니다. 앱을 다시 시작한 뒤 시도하세요.",
    ),
    "mrsReferenced": MessageLookupByLibrary.simpleMessage("사용 중"),
    "mrsResolveDns": MessageLookupByLibrary.simpleMessage("DNS 규칙으로 도메인 확인"),
    "mrsResolveDnsDesc": MessageLookupByLibrary.simpleMessage(
      "켜면 도메인을 현재 DNS 설정으로 IP로 확인한 뒤 해당 IP도 매칭합니다",
    ),
    "mrsRules": m75,
    "mrsTapAction": MessageLookupByLibrary.simpleMessage("탭 동작"),
    "mrsVia": m76,
    "mrsViewRules": MessageLookupByLibrary.simpleMessage("규칙 목록 보기"),
    "mtuCustomDesc": MessageLookupByLibrary.simpleMessage("MTU 값을 직접 입력합니다."),
    "mtuJumboDesc": MessageLookupByLibrary.simpleMessage(
      "점보 프레임: 패킷 수는 줄지만 링크 전체가 9000을 지원해야 합니다.",
    ),
    "mtuMediumDesc": MessageLookupByLibrary.simpleMessage(
      "오버헤드와 호환성의 균형을 맞춘 더 큰 MTU.",
    ),
    "name": MessageLookupByLibrary.simpleMessage("이름"),
    "nameSort": MessageLookupByLibrary.simpleMessage("이름순 정렬"),
    "nameserver": MessageLookupByLibrary.simpleMessage("네임서버"),
    "nameserverDesc": MessageLookupByLibrary.simpleMessage("도메인 이름 해석"),
    "nameserverPolicy": MessageLookupByLibrary.simpleMessage("네임서버 정책"),
    "nameserverPolicyDesc": MessageLookupByLibrary.simpleMessage(
      "특정 도메인용 DNS 정책 지정",
    ),
    "natCopyResult": MessageLookupByLibrary.simpleMessage("결과 복사"),
    "natDescBlocked": MessageLookupByLibrary.simpleMessage(
      "STUN 응답이 없습니다. 방화벽, ISP 또는 아웃바운드가 UDP를 차단했을 수 있습니다.",
    ),
    "natDescCone": MessageLookupByLibrary.simpleMessage(
      "대부분의 P2P와 온라인 게임은 정상적으로 사용할 수 있습니다. 이 서버로는 NAT1–3 중 정확히 어느 유형인지 구분할 수 없으니 다른 서버로 다시 측정해 보세요.",
    ),
    "natDescFullCone": MessageLookupByLibrary.simpleMessage(
      "NAT1: 모든 외부 호스트가 접속할 수 있어 P2P, 게임, 음성 통화에 가장 좋습니다.",
    ),
    "natDescOpen": MessageLookupByLibrary.simpleMessage(
      "NAT가 없어 외부에서 직접 접속할 수 있으며 P2P와 게임에 최적입니다.",
    ),
    "natDescPortRestricted": MessageLookupByLibrary.simpleMessage(
      "NAT3: 연락한 주소와 포트만 응답할 수 있어 일부 P2P와 게임은 중계가 필요할 수 있습니다.",
    ),
    "natDescRestricted": MessageLookupByLibrary.simpleMessage(
      "NAT2: 먼저 연락한 주소만 응답할 수 있으며 대부분의 P2P와 게임이 잘 동작합니다.",
    ),
    "natDescSymmetric": MessageLookupByLibrary.simpleMessage(
      "NAT4: 목적지마다 다른 포트가 매핑되어 P2P 직접 연결이 어렵고 보통 중계가 필요합니다.",
    ),
    "natDescUnknown": MessageLookupByLibrary.simpleMessage(
      "NAT 유형을 판단할 수 없습니다.",
    ),
    "natErrorUnavailable": MessageLookupByLibrary.simpleMessage(
      "STUN 서버에 연결할 수 없습니다",
    ),
    "natErrorUnsupported": MessageLookupByLibrary.simpleMessage(
      "선택한 아웃바운드는 UDP를 지원하지 않습니다",
    ),
    "natExternalIp": MessageLookupByLibrary.simpleMessage("외부 IP"),
    "natExternalPort": MessageLookupByLibrary.simpleMessage("외부 포트"),
    "natFiltering": MessageLookupByLibrary.simpleMessage("필터링 동작"),
    "natLocalIp": MessageLookupByLibrary.simpleMessage("로컬 IP"),
    "natMapping": MessageLookupByLibrary.simpleMessage("매핑 동작"),
    "natMappingAddress": MessageLookupByLibrary.simpleMessage("주소 종속"),
    "natMappingAddressPort": MessageLookupByLibrary.simpleMessage("주소 및 포트 종속"),
    "natMappingDependent": MessageLookupByLibrary.simpleMessage("목적지 종속"),
    "natMappingIndependent": MessageLookupByLibrary.simpleMessage("엔드포인트 독립"),
    "natPhaseBinding": MessageLookupByLibrary.simpleMessage("바인딩"),
    "natPhaseFiltering": MessageLookupByLibrary.simpleMessage("필터링"),
    "natPhaseMapping": MessageLookupByLibrary.simpleMessage("매핑"),
    "natPortPreserve": MessageLookupByLibrary.simpleMessage("포트 유지"),
    "natPreserved": MessageLookupByLibrary.simpleMessage("유지"),
    "natProxyTip": MessageLookupByLibrary.simpleMessage(
      "프록시를 통하면 결과는 로컬 네트워크가 아니라 아웃바운드 노드 쪽 NAT를 나타냅니다.",
    ),
    "natRandomized": MessageLookupByLibrary.simpleMessage("무작위"),
    "natReady": MessageLookupByLibrary.simpleMessage("아래 버튼을 눌러 시작하세요"),
    "natResult": MessageLookupByLibrary.simpleMessage("감지 결과"),
    "natRetest": MessageLookupByLibrary.simpleMessage("다시 감지"),
    "natServer": MessageLookupByLibrary.simpleMessage("STUN 서버"),
    "natServerCustom": MessageLookupByLibrary.simpleMessage("사용자 지정 서버"),
    "natServerHint": MessageLookupByLibrary.simpleMessage(
      "호스트:포트 (예: stun.example.com:3478)",
    ),
    "natServerInvalid": MessageLookupByLibrary.simpleMessage(
      "올바른 호스트:포트를 입력하세요",
    ),
    "natStart": MessageLookupByLibrary.simpleMessage("감지 시작"),
    "natTest": MessageLookupByLibrary.simpleMessage("NAT 감지"),
    "natTestDesc": MessageLookupByLibrary.simpleMessage(
      "NAT 유형을 측정합니다. 게임과 P2P가 직접 연결되는지는 이것으로 결정됩니다",
    ),
    "natTestDescShort": MessageLookupByLibrary.simpleMessage(
      "NAT 유형과 UDP 연결성 검사",
    ),
    "natType": MessageLookupByLibrary.simpleMessage("NAT 유형"),
    "natTypeBlocked": MessageLookupByLibrary.simpleMessage("UDP 차단됨"),
    "natTypeCone": MessageLookupByLibrary.simpleMessage("콘 NAT"),
    "natTypeFullCone": MessageLookupByLibrary.simpleMessage("풀 콘 NAT"),
    "natTypeOpen": MessageLookupByLibrary.simpleMessage("공인 연결"),
    "natTypePortRestricted": MessageLookupByLibrary.simpleMessage(
      "포트 제한 콘 NAT",
    ),
    "natTypeRestricted": MessageLookupByLibrary.simpleMessage("제한 콘 NAT"),
    "natTypeSymmetric": MessageLookupByLibrary.simpleMessage("대칭형 NAT"),
    "natTypeUnknown": MessageLookupByLibrary.simpleMessage("알 수 없음"),
    "navBarHapticFeedback": MessageLookupByLibrary.simpleMessage("모션 피드백"),
    "navBarHapticFeedbackDesc": MessageLookupByLibrary.simpleMessage(
      "하단 내비게이션 바 애니메이션 및 진동 피드백",
    ),
    "navConnections": MessageLookupByLibrary.simpleMessage("연결"),
    "navHome": MessageLookupByLibrary.simpleMessage("홈"),
    "navPalace": MessageLookupByLibrary.simpleMessage("테마"),
    "navTools": MessageLookupByLibrary.simpleMessage("도구"),
    "network": MessageLookupByLibrary.simpleMessage("네트워크"),
    "networkDesc": MessageLookupByLibrary.simpleMessage("네트워크 관련 설정 변경"),
    "networkDetection": MessageLookupByLibrary.simpleMessage("네트워크 진단"),
    "networkErrorRetryLater": MessageLookupByLibrary.simpleMessage(
      "네트워크 오류가 발생했습니다. 나중에 다시 시도해 주세요",
    ),
    "networkFix": MessageLookupByLibrary.simpleMessage("네트워크 복구"),
    "networkFixDesc": MessageLookupByLibrary.simpleMessage(
      "시스템 네트워크 상태 아이콘 문제 복구",
    ),
    "networkFixFailed": MessageLookupByLibrary.simpleMessage(
      "네트워크 복구 설정을 적용하지 못했습니다. 아래 원본 메시지를 펼쳐 보거나 복사할 수 있습니다.",
    ),
    "networkInterface": MessageLookupByLibrary.simpleMessage("네트워크 인터페이스"),
    "networkMatch": MessageLookupByLibrary.simpleMessage("네트워크 일치"),
    "networkMatchHint": MessageLookupByLibrary.simpleMessage(
      "IP, CIDR 또는 Gateway:IP/CIDR 입력",
    ),
    "networkSpeed": MessageLookupByLibrary.simpleMessage("네트워크 속도"),
    "networkSpeedNotification": MessageLookupByLibrary.simpleMessage("속도 알림"),
    "networkSpeedNotificationDesc": MessageLookupByLibrary.simpleMessage(
      "알림 표시줄에 속도 및 구독 정보 표시",
    ),
    "networkType": MessageLookupByLibrary.simpleMessage("네트워크 유형"),
    "neutralScheme": MessageLookupByLibrary.simpleMessage("뉴트럴"),
    "newLogsCount": m77,
    "noAnimation": MessageLookupByLibrary.simpleMessage("기본값"),
    "noBackupFileFound": MessageLookupByLibrary.simpleMessage(
      "백업 파일을 찾을 수 없습니다",
    ),
    "noData": MessageLookupByLibrary.simpleMessage("데이터가 없습니다"),
    "noHotKey": MessageLookupByLibrary.simpleMessage("단축키 없음"),
    "noIcon": MessageLookupByLibrary.simpleMessage("아이콘 없음"),
    "noImportableFiles": MessageLookupByLibrary.simpleMessage(
      "가져올 수 있는 설정 파일을 찾지 못했습니다. 지원: 비어 있지 않은 .yaml, .yml, .json, .txt 파일.",
    ),
    "noInfo": MessageLookupByLibrary.simpleMessage("정보 없음"),
    "noMatchedLogs": MessageLookupByLibrary.simpleMessage("조건에 맞는 로그가 없습니다"),
    "noMoreInfoDesc": MessageLookupByLibrary.simpleMessage("추가 정보가 없습니다"),
    "noNetwork": MessageLookupByLibrary.simpleMessage("네트워크 없음"),
    "noNetworkApp": MessageLookupByLibrary.simpleMessage("네트워크 미사용 앱"),
    "noNodePrefix": MessageLookupByLibrary.simpleMessage("접두사 없음"),
    "noProxy": MessageLookupByLibrary.simpleMessage("프록시 없음"),
    "noProxyDesc": MessageLookupByLibrary.simpleMessage(
      "프로필을 생성하거나 유효한 프로필을 추가하세요",
    ),
    "noResolve": MessageLookupByLibrary.simpleMessage("IP 미해석"),
    "noSettingsAvailable": MessageLookupByLibrary.simpleMessage(
      "사용 가능한 설정이 없습니다",
    ),
    "noStatusAvailable": MessageLookupByLibrary.simpleMessage("상태를 가져올 수 없습니다"),
    "noUsageData": MessageLookupByLibrary.simpleMessage("사용량 통계 없음"),
    "node": MessageLookupByLibrary.simpleMessage("노드"),
    "nodeAdd": MessageLookupByLibrary.simpleMessage("노드 추가"),
    "nodeClipboardDesc": MessageLookupByLibrary.simpleMessage(
      "공유 링크, Base64, YAML 조각 지원",
    ),
    "nodeCopied": MessageLookupByLibrary.simpleMessage("복사했습니다"),
    "nodeDefinition": MessageLookupByLibrary.simpleMessage("노드 정의(YAML)"),
    "nodeExclusion": MessageLookupByLibrary.simpleMessage("노드 제외"),
    "nodeExclusionDesc": MessageLookupByLibrary.simpleMessage(
      "지정한 키워드와 일치하는 노드 제외",
    ),
    "nodeExclusionPlaceholder": MessageLookupByLibrary.simpleMessage(
      "HK|홍콩|🇭🇰",
    ),
    "nodeExportAll": MessageLookupByLibrary.simpleMessage("모두 YAML로 내보내기"),
    "nodeFileDesc": MessageLookupByLibrary.simpleMessage("파일에서 노드 읽기"),
    "nodeFrontProxy": MessageLookupByLibrary.simpleMessage("전방 프록시"),
    "nodeFrontProxyHint": MessageLookupByLibrary.simpleMessage(
      "착지 노드는 이 프록시나 그룹을 거쳐 연결됩니다. 비우면 직접 연결",
    ),
    "nodeImport": MessageLookupByLibrary.simpleMessage("노드 가져오기"),
    "nodeImportClipboard": MessageLookupByLibrary.simpleMessage("클립보드에서"),
    "nodeImportEmpty": MessageLookupByLibrary.simpleMessage(
      "유효한 노드를 찾을 수 없습니다",
    ),
    "nodeImportFile": MessageLookupByLibrary.simpleMessage("파일에서"),
    "nodeImportImage": MessageLookupByLibrary.simpleMessage("이미지에서 인식"),
    "nodeImportNothing": MessageLookupByLibrary.simpleMessage(
      "가져올 수 있는 노드를 찾지 못했습니다",
    ),
    "nodeImportPaste": MessageLookupByLibrary.simpleMessage("텍스트 붙여넣기"),
    "nodeImportPasteHint": MessageLookupByLibrary.simpleMessage(
      "한 줄에 링크 하나, 또는 Base64, YAML",
    ),
    "nodeImportResultDesc": m78,
    "nodeImportResultTitle": MessageLookupByLibrary.simpleMessage("가져오기 결과"),
    "nodeImportScan": MessageLookupByLibrary.simpleMessage("QR 코드 스캔"),
    "nodeImportSkipped": m79,
    "nodeInvalidDefinition": MessageLookupByLibrary.simpleMessage(
      "완전한 노드가 아닙니다: 이름, 종류, 서버, 포트가 필요합니다",
    ),
    "nodeLibrary": MessageLookupByLibrary.simpleMessage("노드 라이브러리"),
    "nodeLibraryEmpty": MessageLookupByLibrary.simpleMessage(
      "아직 노드가 없습니다. 오른쪽 위 +에서 첫 노드를 가져오세요",
    ),
    "nodeLibraryMountDesc": MessageLookupByLibrary.simpleMessage(
      "저장한 단일 노드, 전방 프록시와 공유",
    ),
    "nodeManualDesc": MessageLookupByLibrary.simpleMessage(
      "공유 링크, Base64, YAML 지원",
    ),
    "nodeName": MessageLookupByLibrary.simpleMessage("노드 이름"),
    "nodePrefix": MessageLookupByLibrary.simpleMessage("노드 접두사"),
    "nodePrefixValue": m80,
    "nodeQrcodeDesc": MessageLookupByLibrary.simpleMessage("노드 공유 QR 코드 스캔"),
    "nodeRole": MessageLookupByLibrary.simpleMessage("노드 용도"),
    "nodeShareUri": MessageLookupByLibrary.simpleMessage("노드 링크 복사"),
    "nodeShareYaml": MessageLookupByLibrary.simpleMessage("YAML 복사"),
    "nodeShareYamlOnly": MessageLookupByLibrary.simpleMessage(
      "이 노드 종류는 링크 형식이 없어 복사하지 않았습니다. YAML을 사용하세요",
    ),
    "nodeSwitchFailedRestored": MessageLookupByLibrary.simpleMessage(
      "노드 전환에 실패하여 이전 노드로 복원했습니다. 구독을 업데이트한 뒤 다시 전환하세요.",
    ),
    "nodeTestFailed": MessageLookupByLibrary.simpleMessage("사용 불가"),
    "nodesSort": MessageLookupByLibrary.simpleMessage("노드 정렬"),
    "none": MessageLookupByLibrary.simpleMessage("없음"),
    "notRecommended": MessageLookupByLibrary.simpleMessage("권장하지 않음"),
    "notSelectedTip": MessageLookupByLibrary.simpleMessage(
      "현재 프록시 그룹은 선택할 수 없습니다",
    ),
    "notUnlocked": MessageLookupByLibrary.simpleMessage("잠김"),
    "notificationHighPriority": MessageLookupByLibrary.simpleMessage("높은 우선순위"),
    "notificationHighPriorityDesc": MessageLookupByLibrary.simpleMessage(
      "포그라운드 높은 우선순위 알림 설정",
    ),
    "notificationHighPriorityTip": MessageLookupByLibrary.simpleMessage(
      "높은 우선순위 알림은 일부 커스텀 OS에서 백그라운드 코어 유지 문제를 완화할 수 있습니다. 현재 VPN 서비스가 정상 작동 중이라면 비활성화를 유지하는 것이 좋습니다. 활성화하시겠습니까?",
    ),
    "ntp": MessageLookupByLibrary.simpleMessage("NTP 시간 동기화"),
    "ntpDesc": MessageLookupByLibrary.simpleMessage("NTP 시간 동기화 서비스 사용"),
    "ntpInterval": MessageLookupByLibrary.simpleMessage("업데이트 간격"),
    "ntpPort": MessageLookupByLibrary.simpleMessage("포트"),
    "ntpServer": MessageLookupByLibrary.simpleMessage("서버"),
    "ntpStatus": MessageLookupByLibrary.simpleMessage("상태"),
    "ntpStatusDesc": MessageLookupByLibrary.simpleMessage("NTP 시간 동기화 서비스 활성화"),
    "nullNodeDesc": MessageLookupByLibrary.simpleMessage(
      "노드가 없습니다. 먼저 노드를 추가하세요",
    ),
    "nullProfileDesc": MessageLookupByLibrary.simpleMessage(
      "프로필이 없습니다. 프로필을 추가해주세요",
    ),
    "nullTip": m81,
    "nullUdpConnections": MessageLookupByLibrary.simpleMessage("UDP 연결이 없습니다"),
    "numberRangeInvalid": m82,
    "numberTip": m83,
    "officialChannel": MessageLookupByLibrary.simpleMessage("공식 채널"),
    "officialWebsite": MessageLookupByLibrary.simpleMessage("공식 웹사이트"),
    "oneColumn": MessageLookupByLibrary.simpleMessage("1열"),
    "onlinePanel": MessageLookupByLibrary.simpleMessage("온라인 패널"),
    "onlyIcon": MessageLookupByLibrary.simpleMessage("아이콘만"),
    "onlyOtherApps": MessageLookupByLibrary.simpleMessage("제3자 앱만"),
    "onlyShow": m84,
    "onlyStatisticsProxy": MessageLookupByLibrary.simpleMessage("프록시 트래픽만 집계"),
    "onlyStatisticsProxyDesc": MessageLookupByLibrary.simpleMessage(
      "프록시를 통과하는 트래픽만 계산",
    ),
    "openDashboard": MessageLookupByLibrary.simpleMessage("Zashboard 열기"),
    "openRouterAdmin": MessageLookupByLibrary.simpleMessage("게이트웨이 열기"),
    "openSettings": MessageLookupByLibrary.simpleMessage("설정 열기"),
    "operationFailedDetail": MessageLookupByLibrary.simpleMessage(
      "작업에 실패했고 원인을 확인할 수 없습니다. 아래 원본 메시지를 펼쳐 보거나 복사할 수 있습니다.",
    ),
    "operatorOrAsn": MessageLookupByLibrary.simpleMessage("소속 / ASN"),
    "options": MessageLookupByLibrary.simpleMessage("옵션"),
    "organizationDomain": MessageLookupByLibrary.simpleMessage("조직 / 도메인"),
    "other": MessageLookupByLibrary.simpleMessage("기타"),
    "otherSettings": MessageLookupByLibrary.simpleMessage("향상된 도구"),
    "otherSettingsDesc": MessageLookupByLibrary.simpleMessage("향상된 도구 설정 수정"),
    "outboundMode": MessageLookupByLibrary.simpleMessage("아웃바운드 모드"),
    "override": MessageLookupByLibrary.simpleMessage("오버라이드"),
    "overrideDesc": MessageLookupByLibrary.simpleMessage("프록시 관련 설정 오버라이드"),
    "overrideDestination": MessageLookupByLibrary.simpleMessage("대상 주소 덮어쓰기"),
    "overrideDestinationDesc": MessageLookupByLibrary.simpleMessage(
      "탐지된 실제 도메인으로 경로 선택",
    ),
    "overrideDns": MessageLookupByLibrary.simpleMessage("DNS 오버라이드"),
    "overrideDnsDesc": MessageLookupByLibrary.simpleMessage(
      "프로필의 DNS 설정을 덮어씁니다",
    ),
    "overrideExperimental": MessageLookupByLibrary.simpleMessage(
      "실험적 기능 오버라이드",
    ),
    "overrideExperimentalDesc": MessageLookupByLibrary.simpleMessage(
      "프로필의 실험적 설정을 덮어씁니다",
    ),
    "overrideNtp": MessageLookupByLibrary.simpleMessage("NTP 오버라이드"),
    "overrideNtpDesc": MessageLookupByLibrary.simpleMessage(
      "프로필의 NTP 설정을 덮어씁니다",
    ),
    "overrideOriginRules": MessageLookupByLibrary.simpleMessage("원래 규칙 덮어쓰기"),
    "overrideSniffer": MessageLookupByLibrary.simpleMessage("스니퍼 오버라이드"),
    "overrideSnifferDesc": MessageLookupByLibrary.simpleMessage(
      "프로필의 스니퍼 설정을 덮어씁니다",
    ),
    "overrideTestUrl": MessageLookupByLibrary.simpleMessage("테스트 URL 덮어쓰기"),
    "overrideTunnel": MessageLookupByLibrary.simpleMessage("터널 오버라이드"),
    "overrideTunnelDesc": MessageLookupByLibrary.simpleMessage(
      "프로필의 터널 설정을 덮어씁니다",
    ),
    "packageListPermissionDenied": MessageLookupByLibrary.simpleMessage(
      "권한이 거부되었습니다. 앱 목록에 접근할 수 없습니다.",
    ),
    "packageListPermissionRequired": MessageLookupByLibrary.simpleMessage(
      "설치된 앱 목록을 확인하려면 권한이 필요합니다. 허용하시겠습니까?",
    ),
    "palette": MessageLookupByLibrary.simpleMessage("팔레트"),
    "parsePureIp": MessageLookupByLibrary.simpleMessage("순수 IP 연결 분석"),
    "parsePureIpDesc": MessageLookupByLibrary.simpleMessage("IP만 있어도 대상 식별"),
    "password": MessageLookupByLibrary.simpleMessage("비밀번호"),
    "paste": MessageLookupByLibrary.simpleMessage("붙여넣기"),
    "pianoWave": MessageLookupByLibrary.simpleMessage("피아노 웨이브"),
    "pin": MessageLookupByLibrary.simpleMessage("고정"),
    "pleaseBindWebDAV": MessageLookupByLibrary.simpleMessage("WebDAV를 연결해 주세요"),
    "pleaseCloseSystemProxyFirst": MessageLookupByLibrary.simpleMessage(
      "먼저 시스템 프록시를 꺼주세요",
    ),
    "pleaseCloseTunFirst": MessageLookupByLibrary.simpleMessage(
      "먼저 TUN 모드를 꺼주세요",
    ),
    "pleaseEnterScriptName": MessageLookupByLibrary.simpleMessage(
      "스크립트 이름을 입력하세요",
    ),
    "pleaseInputAdminPassword": MessageLookupByLibrary.simpleMessage(
      "관리자 비밀번호를 입력하세요",
    ),
    "pleaseUploadFile": MessageLookupByLibrary.simpleMessage("파일을 업로드해 주세요"),
    "pleaseUploadValidQrcode": MessageLookupByLibrary.simpleMessage(
      "유효한 QR 코드 이미지를 업로드해 주세요",
    ),
    "port": MessageLookupByLibrary.simpleMessage("포트"),
    "portConflictTip": MessageLookupByLibrary.simpleMessage(
      "중복되지 않는 포트를 입력하세요",
    ),
    "portTip": m85,
    "pouringHourGlass": MessageLookupByLibrary.simpleMessage("흐르는 모래시계"),
    "pouringHourGlassRefined": MessageLookupByLibrary.simpleMessage("정밀 모래시계"),
    "powerSwitch": MessageLookupByLibrary.simpleMessage("전원 스위치"),
    "preferH3Desc": MessageLookupByLibrary.simpleMessage("DoH에서 HTTP/3 우선 사용"),
    "pressKeyboard": MessageLookupByLibrary.simpleMessage("키를 누르세요"),
    "preview": MessageLookupByLibrary.simpleMessage("미리보기"),
    "privacyCopyMasked": MessageLookupByLibrary.simpleMessage(
      "개인정보 모드 켜짐 — 원본이 아닌 가려진 값을 복사했습니다.",
    ),
    "privacyMode": MessageLookupByLibrary.simpleMessage("개인정보 모드"),
    "privacyModeAlreadyOn": MessageLookupByLibrary.simpleMessage(
      "개인정보 모드가 이미 켜져 있습니다. 끄려면 상단 배너를 누르세요.",
    ),
    "privacyModeDesc": MessageLookupByLibrary.simpleMessage("민감한 정보를 가려 캡처 공유"),
    "privacyModeOnBanner": MessageLookupByLibrary.simpleMessage(
      "개인정보 모드 켜짐 — 이름과 주소가 가려졌습니다. 눌러서 끄기.",
    ),
    "privacyModeTitleHint": MessageLookupByLibrary.simpleMessage(
      "길게 누르거나 우클릭해 개인정보 모드 진입",
    ),
    "privacyPermInstallBody": MessageLookupByLibrary.simpleMessage(
      "이 앱은 Android의 REQUEST_INSTALL_PACKAGES 권한을, 앱 내 업데이트를 선택했을 때 다운로드하고 검증한 업데이트 패키지를 시스템 설치 프로그램에 넘기기 위해서만 선언합니다. 어떤 것도 몰래 설치하지 않습니다. Android 자체 확인 창이 표시되며 거부할 수 있습니다. 이 권한으로 다른 패키지를 설치하지 않습니다.",
    ),
    "privacyPermInstallTitle": MessageLookupByLibrary.simpleMessage(
      "업데이트 설치(Android)",
    ),
    "privacyPermLocalNetworkBody": MessageLookupByLibrary.simpleMessage(
      "이 앱은 Android의 ACCESS_LOCAL_NETWORK 권한을, 규칙이 해당 트래픽을 직접 연결하거나 내장 Tailscale 입구로 보낼 때 가정용 라우터, NAS, 프린터 또는 tailnet의 다른 기기처럼 자신의 로컬 네트워크에 있는 기기에 코어가 도달할 수 있도록 선언합니다. 네트워크를 스캔하거나 목록화하는 데 쓰지 않으며, 로컬 기기에 관한 정보는 업로드되거나 백업·로그에 기록되지 않습니다.",
    ),
    "privacyPermLocalNetworkTitle": MessageLookupByLibrary.simpleMessage(
      "로컬 네트워크 접근(Android)",
    ),
    "privacyPermissionsTitle": MessageLookupByLibrary.simpleMessage("권한 안내"),
    "privateIp": MessageLookupByLibrary.simpleMessage("사설 / LAN IP 주소"),
    "process": MessageLookupByLibrary.simpleMessage("프로세스"),
    "processPath": MessageLookupByLibrary.simpleMessage("프로세스 경로"),
    "processPriorityFailed": MessageLookupByLibrary.simpleMessage(
      "프로세스 우선순위 설정에 실패했습니다. 아래 원본 메시지를 펼쳐 보거나 복사할 수 있습니다.",
    ),
    "profile": MessageLookupByLibrary.simpleMessage("프로필"),
    "profileAndRules": MessageLookupByLibrary.simpleMessage("프로필 및 규칙"),
    "profileAutoUpdateFailed": m86,
    "profileAutoUpdateFailedMore": m87,
    "profileAutoUpdateIntervalInvalidValidationDesc":
        MessageLookupByLibrary.simpleMessage("올바른 시간 형식을 입력하세요"),
    "profileAutoUpdateIntervalNullValidationDesc":
        MessageLookupByLibrary.simpleMessage("업데이트 간격을 입력하세요"),
    "profileCurrent": MessageLookupByLibrary.simpleMessage("현재"),
    "profileHasUpdate": MessageLookupByLibrary.simpleMessage(
      "프로필이 수정되었습니다. 자동 업데이트를 끄시겠습니까?",
    ),
    "profileImportFailed": m88,
    "profileManage": MessageLookupByLibrary.simpleMessage("프로필 관리"),
    "profileNameNullValidationDesc": MessageLookupByLibrary.simpleMessage(
      "프로필 이름을 입력하세요",
    ),
    "profileParseErrorDesc": MessageLookupByLibrary.simpleMessage(
      "프로필을 해석할 수 없습니다. 내용이 손상되었거나 지원하지 않는 형식일 수 있습니다. 다시 가져오거나 제공업체에서 새 프로필을 받으세요.",
    ),
    "profileSwitchFailedReason": m89,
    "profileSwitchFailedRollbackReason": m90,
    "profileSwitchMode": MessageLookupByLibrary.simpleMessage("네트워크 구성 전환"),
    "profileSyncSummary": m91,
    "profileSyncSummaryWithFailures": m92,
    "profileUpdateFailed": m93,
    "profileUrlInvalidValidationDesc": MessageLookupByLibrary.simpleMessage(
      "http:// 또는 https://로 시작하는 완전한 URL을 입력하세요.",
    ),
    "profileUrlNullValidationDesc": MessageLookupByLibrary.simpleMessage(
      "프로필 URL을 입력하세요",
    ),
    "profiles": MessageLookupByLibrary.simpleMessage("프로필"),
    "profilesSort": MessageLookupByLibrary.simpleMessage("프로필 정렬"),
    "progress": MessageLookupByLibrary.simpleMessage("프로세스"),
    "project": MessageLookupByLibrary.simpleMessage("프로젝트"),
    "projectLinks": MessageLookupByLibrary.simpleMessage("프로젝트 링크"),
    "providerSideLoadEmpty": MessageLookupByLibrary.simpleMessage(
      "선택한 파일이 비어 있어 아무것도 불러오지 않았습니다",
    ),
    "providerSideLoadSeeded": m94,
    "providerSideLoaded": m95,
    "providerUpdated": m96,
    "providerVerifiedLatest": m97,
    "providers": MessageLookupByLibrary.simpleMessage("프로바이더"),
    "providersCount": m98,
    "providersNoneToUpdate": MessageLookupByLibrary.simpleMessage(
      "업데이트할 프로바이더가 없습니다",
    ),
    "providersNoneToUpdateProxy": MessageLookupByLibrary.simpleMessage(
      "업데이트할 프록시 세트가 없습니다",
    ),
    "providersNoneToUpdateRule": MessageLookupByLibrary.simpleMessage(
      "업데이트할 규칙 세트가 없습니다",
    ),
    "providersUpdated": m99,
    "providersUpdatedProxy": m100,
    "providersUpdatedRule": m101,
    "providersUpdatedVerified": m102,
    "providersUpdatedVerifiedProxy": m103,
    "providersUpdatedVerifiedRule": m104,
    "providersVerified": m105,
    "providersVerifiedProxy": m106,
    "providersVerifiedRule": m107,
    "provinceAndCity": MessageLookupByLibrary.simpleMessage("시 / 도 / 도시"),
    "proxies": MessageLookupByLibrary.simpleMessage("프록시"),
    "proxiesCount": MessageLookupByLibrary.simpleMessage("프록시 노드"),
    "proxiesGuideTitle": MessageLookupByLibrary.simpleMessage("프록시 안내"),
    "proxiesSetting": MessageLookupByLibrary.simpleMessage("프록시 설정"),
    "proxy": MessageLookupByLibrary.simpleMessage("프록시"),
    "proxyChains": MessageLookupByLibrary.simpleMessage("프록시 체인"),
    "proxyGroup": MessageLookupByLibrary.simpleMessage("프록시 그룹"),
    "proxyGroupsCount": MessageLookupByLibrary.simpleMessage("프록시 그룹"),
    "proxyNameserver": MessageLookupByLibrary.simpleMessage("프록시용 네임서버"),
    "proxyNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "프록시 노드 도메인 해석",
    ),
    "proxyPort": MessageLookupByLibrary.simpleMessage("프록시 포트"),
    "proxyPortDesc": MessageLookupByLibrary.simpleMessage("Clash 수신 포트 설정"),
    "proxyProviderNodes": MessageLookupByLibrary.simpleMessage("공급자 노드"),
    "proxyProviders": MessageLookupByLibrary.simpleMessage("프록시 프로바이더"),
    "proxyProvidersCount": MessageLookupByLibrary.simpleMessage("프록시 세트"),
    "proxyTraffic": MessageLookupByLibrary.simpleMessage("프록시 트래픽"),
    "pulse": MessageLookupByLibrary.simpleMessage("펄스"),
    "pulsingGrid": MessageLookupByLibrary.simpleMessage("펄싱 그리드"),
    "pumpingHeart": MessageLookupByLibrary.simpleMessage("펌핑 하트"),
    "pureBlackMode": MessageLookupByLibrary.simpleMessage("트루 블랙 모드"),
    "pureBlackModeDesc": MessageLookupByLibrary.simpleMessage(
      "다크 모드에서 배경을 순수 검정으로 표시합니다",
    ),
    "qrcode": MessageLookupByLibrary.simpleMessage("QR 코드"),
    "qrcodeDesc": MessageLookupByLibrary.simpleMessage("QR 코드를 스캔하여 프로필 가져오기"),
    "quicGoDisableEcn": MessageLookupByLibrary.simpleMessage("QUIC ECN 비활성화"),
    "quicGoDisableEcnDesc": MessageLookupByLibrary.simpleMessage(
      "QUIC 혼잡 알림 표시 끄기",
    ),
    "quicGoDisableGso": MessageLookupByLibrary.simpleMessage("QUIC GSO 비활성화"),
    "quicGoDisableGsoDesc": MessageLookupByLibrary.simpleMessage(
      "QUIC 세그먼트 오프로드 끄기",
    ),
    "quicPortSniffer": MessageLookupByLibrary.simpleMessage("QUIC 포트 스니핑"),
    "quickResponse": MessageLookupByLibrary.simpleMessage("빠른 응답"),
    "quickResponseDesc": MessageLookupByLibrary.simpleMessage(
      "네트워크 또는 노드 변경 시 기존 연결 즉시 끊기",
    ),
    "rainbowScheme": MessageLookupByLibrary.simpleMessage("레인보우"),
    "realTimeSpeed": MessageLookupByLibrary.simpleMessage("실시간 속도"),
    "reclaimableMemory": MessageLookupByLibrary.simpleMessage("회수 가능"),
    "recordDelayHistory": MessageLookupByLibrary.simpleMessage("지연 기록 저장"),
    "recordDelayHistoryDesc": MessageLookupByLibrary.simpleMessage(
      "최근 7일 테스트 결과를 이 기기에만 보관",
    ),
    "recovery": MessageLookupByLibrary.simpleMessage("복구"),
    "recoveryAll": MessageLookupByLibrary.simpleMessage("모든 데이터 복구"),
    "recoveryDecryptedTip": MessageLookupByLibrary.simpleMessage(
      "현재 비밀번호로 복호화하여 복구했습니다",
    ),
    "recoveryProfiles": MessageLookupByLibrary.simpleMessage("프로필만 복구"),
    "recoveryStrategy": MessageLookupByLibrary.simpleMessage("복구 전략"),
    "recoveryStrategyCompatibleDesc": MessageLookupByLibrary.simpleMessage(
      "백업을 현재 데이터에 병합해 지킬 수 있는 것은 지킵니다.",
    ),
    "recoveryStrategyDesc_compatible": MessageLookupByLibrary.simpleMessage(
      "기존 항목 유지 및 ID 기준 백업 병합",
    ),
    "recoveryStrategyDesc_override": MessageLookupByLibrary.simpleMessage(
      "기존 항목을 지우고 백업으로 전체 대체",
    ),
    "recoveryStrategyOverrideDesc": MessageLookupByLibrary.simpleMessage(
      "현재 데이터를 백업으로 완전히 교체합니다.",
    ),
    "recoveryStrategy_compatible": MessageLookupByLibrary.simpleMessage("호환"),
    "recoveryStrategy_override": MessageLookupByLibrary.simpleMessage("덮어쓰기"),
    "recoverySuccess": MessageLookupByLibrary.simpleMessage("복구 성공"),
    "redirPort": MessageLookupByLibrary.simpleMessage("Redir 포트"),
    "redo": MessageLookupByLibrary.simpleMessage("다시 실행"),
    "refreshAppList": MessageLookupByLibrary.simpleMessage("앱 목록 새로고침"),
    "refreshAppListConfirm": MessageLookupByLibrary.simpleMessage(
      "앱 목록을 새로고치시겠습니까?",
    ),
    "regExp": MessageLookupByLibrary.simpleMessage("정규식"),
    "regenerate": MessageLookupByLibrary.simpleMessage("다시 생성"),
    "regexInvalid": MessageLookupByLibrary.simpleMessage("정규식 형식이 잘못되었습니다"),
    "regionGroups": MessageLookupByLibrary.simpleMessage("지역 그룹"),
    "regionGroupsTip": MessageLookupByLibrary.simpleMessage(
      "일치하는 노드가 없는 지역은 그룹을 만들지 않으며, 어느 지역에도 해당하지 않는 노드는 「其他节点」(기타 노드)로 분류됩니다",
    ),
    "regionName": MessageLookupByLibrary.simpleMessage("국가/지역 이름"),
    "regionRegex": MessageLookupByLibrary.simpleMessage("일치 정규식"),
    "registerWarp": MessageLookupByLibrary.simpleMessage("Cloudflare WARP 등록"),
    "registerWarpDesc": MessageLookupByLibrary.simpleMessage(
      "WireGuard 랜딩 노드 생성",
    ),
    "registerWarpFailed": MessageLookupByLibrary.simpleMessage("WARP 등록 실패"),
    "registerWarpTip": m108,
    "regularNode": MessageLookupByLibrary.simpleMessage("일반 노드"),
    "regularNodeDesc": MessageLookupByLibrary.simpleMessage(
      "직접 연결되며 선택한 프록시 그룹에 추가됩니다",
    ),
    "reject": MessageLookupByLibrary.simpleMessage("차단"),
    "relatedSettings": MessageLookupByLibrary.simpleMessage("관련 설정"),
    "remainingTraffic": MessageLookupByLibrary.simpleMessage("남은 데이터"),
    "remote": MessageLookupByLibrary.simpleMessage("원격"),
    "remoteBackupDesc": MessageLookupByLibrary.simpleMessage("WebDAV로 데이터 백업"),
    "remoteDestination": MessageLookupByLibrary.simpleMessage("원격 목적지"),
    "remoteRecoveryDesc": MessageLookupByLibrary.simpleMessage(
      "WebDAV에서 데이터 복구",
    ),
    "remove": MessageLookupByLibrary.simpleMessage("제거"),
    "rename": MessageLookupByLibrary.simpleMessage("이름 변경"),
    "replace": MessageLookupByLibrary.simpleMessage("바꾸기"),
    "replaceAll": MessageLookupByLibrary.simpleMessage("모두 바꾸기"),
    "request": MessageLookupByLibrary.simpleMessage("요청"),
    "reset": MessageLookupByLibrary.simpleMessage("초기화"),
    "resetIconCache": MessageLookupByLibrary.simpleMessage("아이콘 캐시 초기화"),
    "resetIconCacheDesc": MessageLookupByLibrary.simpleMessage(
      "로컬 아이콘 캐시를 초기화하시겠습니까? 앱이 원격 링크에서 자동으로 다시 가져오므로 안전한 작업입니다.",
    ),
    "resetTip": MessageLookupByLibrary.simpleMessage("정말 초기화하시겠습니까?"),
    "resizeTile": MessageLookupByLibrary.simpleMessage("타일 크기 조정"),
    "resourceBundled": MessageLookupByLibrary.simpleMessage("내장"),
    "resourceChannel": MessageLookupByLibrary.simpleMessage("채널"),
    "resources": MessageLookupByLibrary.simpleMessage("외부 리소스"),
    "resourcesDesc": MessageLookupByLibrary.simpleMessage("외부 리소스 및 규칙 세트 보기"),
    "respectRules": MessageLookupByLibrary.simpleMessage("규칙 준수"),
    "respectRulesDesc": MessageLookupByLibrary.simpleMessage("DNS도 분기 규칙을 따름"),
    "restart": MessageLookupByLibrary.simpleMessage("재시작"),
    "restartApp": MessageLookupByLibrary.simpleMessage("앱 재시작"),
    "restartCoreDesc": MessageLookupByLibrary.simpleMessage(
      "코어를 수동으로 재시작하시겠습니까?",
    ),
    "restartCoreFailedSolution": MessageLookupByLibrary.simpleMessage(
      "해결 방법: 몇 초 기다렸다가 다시 시도하세요. 계속 실패하면 앱을 완전히 종료했다가 다시 여세요. 그래도 안 되면 이 안내의 스크린샷을 보내 주세요.",
    ),
    "restartCoreTitle": MessageLookupByLibrary.simpleMessage("코어 재시작"),
    "restartTip": MessageLookupByLibrary.simpleMessage("TUN 재시작 후 적용됩니다"),
    "restore": MessageLookupByLibrary.simpleMessage("이전 크기로"),
    "restoreBundled": MessageLookupByLibrary.simpleMessage("내장 버전으로 복원"),
    "restoreDefaults": MessageLookupByLibrary.simpleMessage("기본값 복원"),
    "restoreInProgress": MessageLookupByLibrary.simpleMessage(
      "이미 복원이 진행 중입니다. 완료될 때까지 기다려 주세요.",
    ),
    "restoreStageApplying": MessageLookupByLibrary.simpleMessage(
      "백업을 적용하는 중입니다. 앱을 열어 두세요…",
    ),
    "restoreStageDecrypting": MessageLookupByLibrary.simpleMessage(
      "백업을 복호화하고 읽는 중…",
    ),
    "restoreStageDownloading": m109,
    "restoreStageListing": MessageLookupByLibrary.simpleMessage(
      "서버에서 백업 목록을 가져오는 중…",
    ),
    "retry": MessageLookupByLibrary.simpleMessage("재시도"),
    "rightClickBehavior": MessageLookupByLibrary.simpleMessage("우클릭"),
    "ring": MessageLookupByLibrary.simpleMessage("링"),
    "ripple": MessageLookupByLibrary.simpleMessage("물결 리플"),
    "rootDaemonWatch": MessageLookupByLibrary.simpleMessage("규칙 와치독"),
    "rootDaemonWatchDesc": MessageLookupByLibrary.simpleMessage(
      "루트 모드가 실행되는 동안 주소나 테더링 인터페이스가 바뀌면 그 규칙을 다시 적용하고, 비정상 종료 후 남은 흔적을 정리합니다.",
    ),
    "rootEbpfHelp": MessageLookupByLibrary.simpleMessage(
      "이 커널은 eBPF를 제공하지 않아 BPF2SOCKS를 실행할 수 없습니다. 다른 루트 모드를 선택하거나 eBPF가 활성화된 커널을 사용하세요.",
    ),
    "rootGuide": MessageLookupByLibrary.simpleMessage("사용 가이드"),
    "rootGuideNotes": MessageLookupByLibrary.simpleMessage("참고 사항"),
    "rootGuidePrereq": MessageLookupByLibrary.simpleMessage("전제 조건"),
    "rootGuideScenes": MessageLookupByLibrary.simpleMessage("사용 시기"),
    "rootGuideSteps": MessageLookupByLibrary.simpleMessage("활성화 및 전환 방법"),
    "rootGuideTroubles": MessageLookupByLibrary.simpleMessage("문제 해결"),
    "rootNoRootHelp": MessageLookupByLibrary.simpleMessage(
      "루트 권한이 없습니다: 루트 관리자(Magisk, KernelSU 또는 APatch)에서 이 앱에 슈퍼유저 권한을 부여한 뒤 다시 시도하세요.",
    ),
    "rootStatusEbpfNo": MessageLookupByLibrary.simpleMessage("eBPF: 지원 안 됨"),
    "rootStatusEbpfOk": MessageLookupByLibrary.simpleMessage("eBPF: 지원됨"),
    "rootStatusNoRoot": MessageLookupByLibrary.simpleMessage("루트 권한: 사용할 수 없음"),
    "rootStatusRooted": MessageLookupByLibrary.simpleMessage("루트 권한: 부여됨"),
    "rotatingCircle": MessageLookupByLibrary.simpleMessage("단일 회전"),
    "rotatingPlain": MessageLookupByLibrary.simpleMessage("로테이팅 플레인"),
    "routeAddCount": m110,
    "routeCategoryAi": MessageLookupByLibrary.simpleMessage("AI"),
    "routeCategoryDeveloper": MessageLookupByLibrary.simpleMessage("개발 도구"),
    "routeCategoryFinance": MessageLookupByLibrary.simpleMessage("금융·결제"),
    "routeCategoryGaming": MessageLookupByLibrary.simpleMessage("게임"),
    "routeCategorySocial": MessageLookupByLibrary.simpleMessage("소셜·메신저"),
    "routeCategoryStreaming": MessageLookupByLibrary.simpleMessage("스트리밍"),
    "routeCategoryTech": MessageLookupByLibrary.simpleMessage("테크"),
    "routeNameInvalid": MessageLookupByLibrary.simpleMessage(
      "이름에 쉼표나 줄바꿈을 포함할 수 없습니다",
    ),
    "routeRemoveCount": m111,
    "routeTarget": MessageLookupByLibrary.simpleMessage("기본 출구"),
    "routeTrace": MessageLookupByLibrary.simpleMessage("라우트 추적"),
    "routeTraceChain": MessageLookupByLibrary.simpleMessage("프록시 체인"),
    "routeTraceCheckedRules": MessageLookupByLibrary.simpleMessage("확인한 규칙"),
    "routeTraceDesc": MessageLookupByLibrary.simpleMessage(
      "도메인이 앱에서 어떻게 해석되고, 어떤 규칙에 걸려, 마지막에 프록시인지 직접인지 추적합니다",
    ),
    "routeTraceDescShort": MessageLookupByLibrary.simpleMessage(
      "도메인의 해석과 라우팅 과정 추적",
    ),
    "routeTraceDns": MessageLookupByLibrary.simpleMessage("DNS 확인"),
    "routeTraceDnsBy": m112,
    "routeTraceDnsIp": MessageLookupByLibrary.simpleMessage("대상이 IP이므로 확인 불필요"),
    "routeTraceDnsSkipped": MessageLookupByLibrary.simpleMessage(
      "매칭 중 IP 확인이 필요하지 않았습니다",
    ),
    "routeTraceFinal": MessageLookupByLibrary.simpleMessage("최종 아웃바운드"),
    "routeTraceHint": MessageLookupByLibrary.simpleMessage("도메인, IP 또는 URL"),
    "routeTraceHostsHit": m113,
    "routeTraceInput": MessageLookupByLibrary.simpleMessage("대상"),
    "routeTraceModeDirect": MessageLookupByLibrary.simpleMessage(
      "다이렉트 모드: 모든 트래픽 직접 연결",
    ),
    "routeTraceModeGlobal": MessageLookupByLibrary.simpleMessage(
      "글로벌 모드: 모든 트래픽이 GLOBAL 사용",
    ),
    "routeTraceNoMatch": MessageLookupByLibrary.simpleMessage(
      "일치하는 규칙이 없어 DIRECT 사용",
    ),
    "routeTraceRules": MessageLookupByLibrary.simpleMessage("규칙 매칭"),
    "routeTraceRulesSummary": m114,
    "routeTraceRulesTotal": m115,
    "routeTraceSkipMissing": MessageLookupByLibrary.simpleMessage("대상이 없어 건너뜀"),
    "routeTraceSkipPass": MessageLookupByLibrary.simpleMessage("PASS로 건너뜀"),
    "routeTraceSkipUdp": MessageLookupByLibrary.simpleMessage("UDP 미지원으로 건너뜀"),
    "routeTraceStopped": MessageLookupByLibrary.simpleMessage(
      "프록시가 실행 중이 아니어서 경로를 추적할 수 없습니다",
    ),
    "routeTraceTrigger": MessageLookupByLibrary.simpleMessage("DNS 확인 실행"),
    "routeTraceTruncated": MessageLookupByLibrary.simpleMessage("처음 3000개만 표시"),
    "routeTraceUdpUnsupported": MessageLookupByLibrary.simpleMessage(
      "이 아웃바운드는 UDP 미지원",
    ),
    "routeTraceViewRules": MessageLookupByLibrary.simpleMessage("확인한 규칙 보기"),
    "rule": MessageLookupByLibrary.simpleMessage("규칙"),
    "ruleAdded": MessageLookupByLibrary.simpleMessage("규칙이 추가되어 적용됐습니다"),
    "ruleAlreadyExists": MessageLookupByLibrary.simpleMessage("이 규칙은 이미 있습니다"),
    "ruleCount": m116,
    "ruleCountIncluded": m117,
    "ruleDescAnd": MessageLookupByLibrary.simpleMessage(
      "모든 하위 조건 일치: ((A),(B)).",
    ),
    "ruleDescDomain": MessageLookupByLibrary.simpleMessage("이 전체 도메인만 일치합니다."),
    "ruleDescDomainKeyword": MessageLookupByLibrary.simpleMessage(
      "이 텍스트를 포함하는 도메인이 일치합니다.",
    ),
    "ruleDescDomainRegex": MessageLookupByLibrary.simpleMessage(
      "정규식으로 도메인을 일치시킵니다.",
    ),
    "ruleDescDomainSuffix": MessageLookupByLibrary.simpleMessage(
      "이 도메인과 모든 하위 도메인이 일치합니다.",
    ),
    "ruleDescDscp": MessageLookupByLibrary.simpleMessage("DSCP 값이 일치합니다."),
    "ruleDescDstPort": MessageLookupByLibrary.simpleMessage("대상 포트가 일치합니다."),
    "ruleDescGeoip": MessageLookupByLibrary.simpleMessage(
      "대상 IP의 국가/지역 코드가 일치합니다.",
    ),
    "ruleDescGeosite": MessageLookupByLibrary.simpleMessage(
      "cn, google 같은 GeoSite 분류와 일치합니다.",
    ),
    "ruleDescInName": MessageLookupByLibrary.simpleMessage("인바운드 이름이 일치합니다."),
    "ruleDescInPort": MessageLookupByLibrary.simpleMessage(
      "인바운드(수신) 포트가 일치합니다.",
    ),
    "ruleDescInType": MessageLookupByLibrary.simpleMessage(
      "SOCKS, TUN 같은 인바운드 유형이 일치합니다.",
    ),
    "ruleDescInUser": MessageLookupByLibrary.simpleMessage(
      "인바운드 사용자 이름이 일치합니다.",
    ),
    "ruleDescIpAsn": MessageLookupByLibrary.simpleMessage(
      "대상 IP의 ASN 번호가 일치합니다.",
    ),
    "ruleDescIpCidr": MessageLookupByLibrary.simpleMessage(
      "203.0.113.0/24 같은 IPv4 범위가 일치합니다.",
    ),
    "ruleDescIpCidr6": MessageLookupByLibrary.simpleMessage(
      "2001:db8::/32 같은 IPv6 범위가 일치합니다.",
    ),
    "ruleDescIpSuffix": MessageLookupByLibrary.simpleMessage(
      "이 접미사로 끝나는 IP가 일치합니다.",
    ),
    "ruleDescMatch": MessageLookupByLibrary.simpleMessage(
      "나머지 모두와 일치합니다(최종 폴백).",
    ),
    "ruleDescNetwork": MessageLookupByLibrary.simpleMessage(
      "tcp 또는 udp 네트워크 유형이 일치합니다.",
    ),
    "ruleDescNot": MessageLookupByLibrary.simpleMessage(
      "하위 조건이 일치하지 않을 때: ((A)).",
    ),
    "ruleDescOr": MessageLookupByLibrary.simpleMessage(
      "하위 조건 중 하나 일치: ((A),(B)).",
    ),
    "ruleDescProcessName": MessageLookupByLibrary.simpleMessage(
      "프로세스(앱) 이름이 일치합니다.",
    ),
    "ruleDescProcessNameRegex": MessageLookupByLibrary.simpleMessage(
      "정규식으로 프로세스 이름을 일치시킵니다.",
    ),
    "ruleDescProcessPath": MessageLookupByLibrary.simpleMessage(
      "프로세스의 전체 경로가 일치합니다.",
    ),
    "ruleDescProcessPathRegex": MessageLookupByLibrary.simpleMessage(
      "정규식으로 프로세스 경로를 일치시킵니다.",
    ),
    "ruleDescRuleSet": MessageLookupByLibrary.simpleMessage(
      "규칙 공급자(규칙 세트)와 일치합니다.",
    ),
    "ruleDescSrcGeoip": MessageLookupByLibrary.simpleMessage(
      "출발지 IP의 국가/지역 코드가 일치합니다.",
    ),
    "ruleDescSrcIpAsn": MessageLookupByLibrary.simpleMessage(
      "출발지 IP의 ASN 번호가 일치합니다.",
    ),
    "ruleDescSrcIpCidr": MessageLookupByLibrary.simpleMessage(
      "출발지 IP 범위가 일치합니다.",
    ),
    "ruleDescSrcIpSuffix": MessageLookupByLibrary.simpleMessage(
      "이 접미사로 끝나는 출발지 IP가 일치합니다.",
    ),
    "ruleDescSrcPort": MessageLookupByLibrary.simpleMessage("출발지 포트가 일치합니다."),
    "ruleDescSubRule": MessageLookupByLibrary.simpleMessage(
      "일치한 트래픽을 하위 규칙 세트로 넘깁니다.",
    ),
    "ruleDescUid": MessageLookupByLibrary.simpleMessage(
      "앱 사용자 ID(UID)가 일치합니다.",
    ),
    "ruleDirectConfirmAction": MessageLookupByLibrary.simpleMessage(
      "그래도 직접 연결",
    ),
    "ruleDirectConsequence": MessageLookupByLibrary.simpleMessage(
      "직접 연결: 프록시를 거치지 않고 바로 연결합니다. 이 대상은 국내·사설망·테일넷으로 판정되어 직접 연결이 분기 규칙에 맞습니다.",
    ),
    "ruleDirectForeignWarning": MessageLookupByLibrary.simpleMessage(
      "경고: 이 대상은 국내로 판정되지 않았습니다. 직접 연결하면 프록시를 우회해 실제 네트워크 주소가 대상에 그대로 노출되고, 중국 외 트래픽은 프록시를 거쳐야 한다는 분기 규칙도 이 규칙으로 덮입니다. 그래도 직접 연결하시겠습니까?",
    ),
    "ruleDirectWarningTitle": MessageLookupByLibrary.simpleMessage(
      "프록시를 우회할까요?",
    ),
    "ruleGroupConsequence": MessageLookupByLibrary.simpleMessage(
      "정책 그룹: 이 대상의 트래픽은 선택한 그룹으로 넘어가 그룹의 현재 선택을 따릅니다.",
    ),
    "ruleHits": MessageLookupByLibrary.simpleMessage("규칙 적중"),
    "ruleName": MessageLookupByLibrary.simpleMessage("규칙 이름"),
    "rulePreviewBody": m118,
    "rulePreviewTitle": MessageLookupByLibrary.simpleMessage("규칙 미리보기"),
    "ruleProviderEntries": MessageLookupByLibrary.simpleMessage("규칙 항목"),
    "ruleProviders": MessageLookupByLibrary.simpleMessage("규칙 프로바이더"),
    "ruleProvidersCount": MessageLookupByLibrary.simpleMessage("규칙 세트"),
    "ruleRejectConsequence": MessageLookupByLibrary.simpleMessage(
      "거부: 이 대상을 차단합니다. 연결이 즉시 끊기고 앱에서 접근할 수 없게 됩니다.",
    ),
    "ruleSendTo": MessageLookupByLibrary.simpleMessage("보낼 곳"),
    "ruleSetFileMismatch": MessageLookupByLibrary.simpleMessage(
      "이 규칙 세트에 제공된 파일이 프로필에 선언된 유형과 일치하지 않습니다. 대개 구독 또는 변환 서비스가 생성한 파일의 문제입니다. 해결 방법: 제공처에 알리거나 다른 소스로 전환한 뒤 다시 동기화하세요.",
    ),
    "ruleSetMissing": m119,
    "ruleSets": MessageLookupByLibrary.simpleMessage("규칙 세트"),
    "ruleSort": MessageLookupByLibrary.simpleMessage("규칙 순서"),
    "ruleTarget": MessageLookupByLibrary.simpleMessage("규칙 목적지"),
    "ruleTargetDirect": MessageLookupByLibrary.simpleMessage("직접 연결"),
    "ruleTargetReject": MessageLookupByLibrary.simpleMessage("거부"),
    "ruleTypeAnd": MessageLookupByLibrary.simpleMessage("AND"),
    "ruleTypeDomain": MessageLookupByLibrary.simpleMessage("도메인"),
    "ruleTypeDomainKeyword": MessageLookupByLibrary.simpleMessage("키워드"),
    "ruleTypeDomainRegex": MessageLookupByLibrary.simpleMessage("정규식"),
    "ruleTypeDomainSuffix": MessageLookupByLibrary.simpleMessage("접미사"),
    "ruleTypeDscp": MessageLookupByLibrary.simpleMessage("DSCP"),
    "ruleTypeDstPort": MessageLookupByLibrary.simpleMessage("목적지 포트"),
    "ruleTypeGeoip": MessageLookupByLibrary.simpleMessage("GeoIP"),
    "ruleTypeGeosite": MessageLookupByLibrary.simpleMessage("GeoSite"),
    "ruleTypeInName": MessageLookupByLibrary.simpleMessage("인바운드 이름"),
    "ruleTypeInPort": MessageLookupByLibrary.simpleMessage("인바운드 포트"),
    "ruleTypeInType": MessageLookupByLibrary.simpleMessage("인바운드 유형"),
    "ruleTypeInUser": MessageLookupByLibrary.simpleMessage("인바운드 사용자"),
    "ruleTypeIpAsn": MessageLookupByLibrary.simpleMessage("IP ASN"),
    "ruleTypeIpCidr": MessageLookupByLibrary.simpleMessage("IP 범위"),
    "ruleTypeIpCidr6": MessageLookupByLibrary.simpleMessage("IPv6 범위"),
    "ruleTypeIpSuffix": MessageLookupByLibrary.simpleMessage("IP 접미사"),
    "ruleTypeMatch": MessageLookupByLibrary.simpleMessage("매치"),
    "ruleTypeNetwork": MessageLookupByLibrary.simpleMessage("네트워크"),
    "ruleTypeNot": MessageLookupByLibrary.simpleMessage("NOT"),
    "ruleTypeOr": MessageLookupByLibrary.simpleMessage("OR"),
    "ruleTypeProcessName": MessageLookupByLibrary.simpleMessage("프로세스 이름"),
    "ruleTypeProcessNameRegex": MessageLookupByLibrary.simpleMessage("이름 정규식"),
    "ruleTypeProcessPath": MessageLookupByLibrary.simpleMessage("프로세스 경로"),
    "ruleTypeProcessPathRegex": MessageLookupByLibrary.simpleMessage("경로 정규식"),
    "ruleTypeRuleSet": MessageLookupByLibrary.simpleMessage("규칙 세트"),
    "ruleTypeSrcGeoip": MessageLookupByLibrary.simpleMessage("출발 GeoIP"),
    "ruleTypeSrcIpAsn": MessageLookupByLibrary.simpleMessage("출발 IP ASN"),
    "ruleTypeSrcIpCidr": MessageLookupByLibrary.simpleMessage("출발 IP 범위"),
    "ruleTypeSrcIpSuffix": MessageLookupByLibrary.simpleMessage("출발 IP 접미사"),
    "ruleTypeSrcPort": MessageLookupByLibrary.simpleMessage("출발 포트"),
    "ruleTypeSubRule": MessageLookupByLibrary.simpleMessage("하위 규칙"),
    "ruleTypeUid": MessageLookupByLibrary.simpleMessage("UID"),
    "rulesCheckedCount": m120,
    "rulesCount": MessageLookupByLibrary.simpleMessage("라우팅 규칙"),
    "rulesRemovedCount": m121,
    "rulesetCheckFailed": MessageLookupByLibrary.simpleMessage(
      "규칙 세트 검사에 실패했습니다",
    ),
    "runMode": MessageLookupByLibrary.simpleMessage("실행 모드"),
    "runModeBpf2socks": MessageLookupByLibrary.simpleMessage(
      "BPF2SOCKS (Root)",
    ),
    "runModeBpf2socksDesc": MessageLookupByLibrary.simpleMessage(
      "eBPF가 낮은 오버헤드로 트래픽을 코어 SOCKS5 포트로 캡처합니다. eBPF를 지원하는 커널이 필요합니다.",
    ),
    "runModeDesc": MessageLookupByLibrary.simpleMessage(
      "Android에서 프록시가 실행되는 방식입니다. VPN 모드는 루트가 필요 없습니다. 다른 모드는 코어를 루트로 실행하며 직접 선택해야 합니다.",
    ),
    "runModeTproxy": MessageLookupByLibrary.simpleMessage("TPROXY (Root)"),
    "runModeTproxyDesc": MessageLookupByLibrary.simpleMessage(
      "코어가 루트로 실행되고 iptables가 트래픽을 투명하게 코어로 보냅니다. VPN 슬롯을 사용하지 않습니다.",
    ),
    "runModeTun2socks": MessageLookupByLibrary.simpleMessage(
      "TUN2SOCKS (Root)",
    ),
    "runModeTun2socksDesc": MessageLookupByLibrary.simpleMessage(
      "TUN 기기가 트래픽을 코어 SOCKS5 포트로 보냅니다. TUN 모드가 이상하게 동작할 때의 대안입니다.",
    ),
    "runModeTunRoot": MessageLookupByLibrary.simpleMessage("TUN (Root)"),
    "runModeTunRootDesc": MessageLookupByLibrary.simpleMessage(
      "코어가 루트로 실행되며 자체 TUN 기기와 경로를 관리합니다.",
    ),
    "runModeVpn": MessageLookupByLibrary.simpleMessage("VPN 모드"),
    "runModeVpnDesc": MessageLookupByLibrary.simpleMessage(
      "Android VPN 서비스를 통해 실행됩니다. 루트가 필요 없으며 기본값입니다.",
    ),
    "runTime": MessageLookupByLibrary.simpleMessage("실행 시간"),
    "runningMode": MessageLookupByLibrary.simpleMessage("실행 모드"),
    "runtimeConfig": MessageLookupByLibrary.simpleMessage("런타임 설정"),
    "rustEngineGuideBody": MessageLookupByLibrary.simpleMessage(
      "무엇: 각 연결이 어느 노드를 쓸지 정하는 규칙 판정을 기본적으로 더 빠른 Rust 엔진이 맡고, Go 엔진이 항상 옆에서 검증합니다.\n기본값: 켜짐. 그대로 두세요. 설정을 불러올 때마다 먼저 프로브 검사를 하며, Rust와 Go의 판정이 완전히 일치(불일치 0)할 때만 Rust가 판정합니다. 불일치가 있거나 엔진을 쓸 수 없으면 전체가 자동으로 Go로 돌아가고 이유가 로그에 남습니다.\n방법: 1. 고급 도구 페이지에서 Rust 규칙 엔진 스위치를 찾으세요. 2. 끄면 순수 Go, 다시 켜면 기본 대체로 돌아갑니다. 3. 전환 후 코어가 자동으로 재로드되어 몇 초 안에 적용됩니다. 앱 재시작은 필요 없습니다.\n바꾸면: 꺼도 분배 결과는 같고 판정 속도만 Go로 돌아갑니다. 켜면 프로브 검사를 다시 통과한 뒤에야 적용됩니다. 기존 연결은 그대로이고 새 연결부터 새 상태로 판정합니다.\n자주 묻는 문제: 로그에 Rust 폴백 경고가 보이면 경고 속 이유를 먼저 확인하세요. Rust를 완전히 끄려면 이 스위치를 끄세요. 스위치 상태는 이 기기에 저장되며 백업 복원이 임의로 켜지 않습니다.",
    ),
    "rustEngineGuideTitle": MessageLookupByLibrary.simpleMessage(
      "Rust 규칙 엔진 안내",
    ),
    "rustEngineSwitch": MessageLookupByLibrary.simpleMessage("Rust 규칙 엔진"),
    "rustEngineSwitchDesc": MessageLookupByLibrary.simpleMessage(
      "규칙 매칭은 Rust 엔진이 담당",
    ),
    "rustEngineSwitchFailed": MessageLookupByLibrary.simpleMessage(
      "Rust 엔진 스위치를 저장하지 못했습니다. 상태는 바뀌지 않았습니다.",
    ),
    "rustEngineSwitchOffToast": MessageLookupByLibrary.simpleMessage(
      "꺼졌습니다: 코어 재로드 후 전부 순수 Go가 판정합니다.",
    ),
    "rustEngineSwitchOnToast": MessageLookupByLibrary.simpleMessage(
      "켜졌습니다: 코어 재로드 후 먼저 프로브 검사를 하며, 불일치가 0일 때만 Rust가 판정합니다. 실패하면 자동으로 Go로 돌아갑니다.",
    ),
    "save": MessageLookupByLibrary.simpleMessage("저장"),
    "saveChanges": MessageLookupByLibrary.simpleMessage("변경사항을 저장하시겠습니까?"),
    "saveTip": MessageLookupByLibrary.simpleMessage("저장하시겠습니까?"),
    "script": MessageLookupByLibrary.simpleMessage("오버라이드 스크립트"),
    "scriptDesc": MessageLookupByLibrary.simpleMessage(
      "JavaScript 오버라이드 스크립트 설정",
    ),
    "scriptFileEmpty": MessageLookupByLibrary.simpleMessage(
      "선택한 스크립트 파일이 비어 있어 아무것도 가져오지 않았습니다.",
    ),
    "scriptOptAcademic": MessageLookupByLibrary.simpleMessage("학술·연구"),
    "scriptOptAddAllNodes": MessageLookupByLibrary.simpleMessage(
      "모든 노드를 라우팅 그룹에 추가",
    ),
    "scriptOptAllowDirectQuic": MessageLookupByLibrary.simpleMessage(
      "직접 QUIC 허용",
    ),
    "scriptOptAutoSelect": MessageLookupByLibrary.simpleMessage("자동 선택"),
    "scriptOptBlockForeignQuic": MessageLookupByLibrary.simpleMessage(
      "해외 QUIC 차단",
    ),
    "scriptOptBlockWebRtc": MessageLookupByLibrary.simpleMessage("WebRTC 차단"),
    "scriptOptFailover": MessageLookupByLibrary.simpleMessage("장애 조치"),
    "scriptOptFilterHighMultiplier": MessageLookupByLibrary.simpleMessage(
      "높은 배율 노드 제외",
    ),
    "scriptOptFilterLowMultiplier": MessageLookupByLibrary.simpleMessage(
      "낮은 배율 노드 제외",
    ),
    "scriptOptFilterNonRegion": MessageLookupByLibrary.simpleMessage(
      "지역 외 노드 제외",
    ),
    "scriptOptForceTun": MessageLookupByLibrary.simpleMessage("TUN 강제"),
    "scriptOptHideRegionManualGroups": MessageLookupByLibrary.simpleMessage(
      "지역 수동 선택 그룹 숨기기",
    ),
    "scriptOptHighLowMultiplierGroups": MessageLookupByLibrary.simpleMessage(
      "고저 배율 그룹 생성",
    ),
    "scriptOptLoadBalance": MessageLookupByLibrary.simpleMessage("부하 분산"),
    "scriptOptManualSelect": MessageLookupByLibrary.simpleMessage("수동 선택"),
    "scriptOptMinimalCnGlobal": MessageLookupByLibrary.simpleMessage(
      "국내외 미니멀 라우팅",
    ),
    "scriptOptMinimalMode": MessageLookupByLibrary.simpleMessage("미니멀 모드"),
    "scriptOptMultiplierGroups": MessageLookupByLibrary.simpleMessage(
      "배율 그룹 생성",
    ),
    "scriptOptPreferCnDns": MessageLookupByLibrary.simpleMessage(
      "국내 DNS 가속 우선",
    ),
    "scriptOptPreferIpv6Nodes": MessageLookupByLibrary.simpleMessage(
      "IPv6 노드 우선",
    ),
    "scriptOptProxyIpv4First": MessageLookupByLibrary.simpleMessage(
      "프록시 IPv4 우선",
    ),
    "scriptOptProxyIpv6First": MessageLookupByLibrary.simpleMessage(
      "프록시 IPv6 우선",
    ),
    "scriptOptRegionAutoGroups": MessageLookupByLibrary.simpleMessage(
      "지역 자동 선택 그룹 생성",
    ),
    "scriptOptRemoteTools": MessageLookupByLibrary.simpleMessage("원격 제어 도구"),
    "scriptOptResidentialGroups": MessageLookupByLibrary.simpleMessage(
      "가정용 노드 그룹 생성",
    ),
    "scriptOtherOptions": MessageLookupByLibrary.simpleMessage("기타 설정"),
    "scriptPermissionDesc": MessageLookupByLibrary.simpleMessage(
      "스크립트는 지정한 프로필에서만 실행됩니다(기본값: 지정 없음). 해당 프로필의 전체 구성(노드 자격 증명 포함)을 읽고 다시 쓸 수 있지만 네트워크나 파일에는 접근할 수 없습니다. 신뢰하는 스크립트만 지정하세요.",
    ),
    "search": MessageLookupByLibrary.simpleMessage("검색"),
    "searchIcons": MessageLookupByLibrary.simpleMessage("아이콘 검색"),
    "searchRuleSets": MessageLookupByLibrary.simpleMessage("규칙 세트 검색"),
    "searchServices": MessageLookupByLibrary.simpleMessage("서비스 이름 검색"),
    "seconds": MessageLookupByLibrary.simpleMessage("초"),
    "secretCopied": MessageLookupByLibrary.simpleMessage("비밀번호가 클립보드에 복사되었습니다"),
    "selectAll": MessageLookupByLibrary.simpleMessage("전체 선택"),
    "selectBackupVersion": MessageLookupByLibrary.simpleMessage("백업 버전 선택"),
    "selectIcon": MessageLookupByLibrary.simpleMessage("아이콘 선택"),
    "selected": MessageLookupByLibrary.simpleMessage("선택됨"),
    "selectedCountTitle": m122,
    "serviceReady": MessageLookupByLibrary.simpleMessage("서비스 준비 완료"),
    "serviceRunning": MessageLookupByLibrary.simpleMessage("서비스 실행 중"),
    "serviceStartStopFailed": m123,
    "setcapFailedFallback": MessageLookupByLibrary.simpleMessage(
      "파일 capability를 부여할 수 없어 setuid로 대체했습니다",
    ),
    "setcapNotInstalledFallback": MessageLookupByLibrary.simpleMessage(
      "setcap이 설치되어 있지 않아 setuid로 대체했습니다",
    ),
    "settings": MessageLookupByLibrary.simpleMessage("설정"),
    "sharedAddress": MessageLookupByLibrary.simpleMessage("공유 주소"),
    "show": MessageLookupByLibrary.simpleMessage("표시"),
    "showHiddenItems": MessageLookupByLibrary.simpleMessage("숨겨진 그룹 표시"),
    "showMenu": MessageLookupByLibrary.simpleMessage("메뉴 열기"),
    "showPanel": MessageLookupByLibrary.simpleMessage("창 표시"),
    "showStartSwitch": MessageLookupByLibrary.simpleMessage("스위치 버튼 표시"),
    "showStartSwitchDesc": MessageLookupByLibrary.simpleMessage(
      "홈 화면에 독립 스위치 표시",
    ),
    "shrink": MessageLookupByLibrary.simpleMessage("축소"),
    "sidebarFlyout": MessageLookupByLibrary.simpleMessage("호버 패널"),
    "sidebarFlyoutDelay": MessageLookupByLibrary.simpleMessage("표시 지연"),
    "sidebarFlyoutDelayDesc": MessageLookupByLibrary.simpleMessage(
      "포인터가 탐색 위에 머문 뒤 플라이아웃이 열리기까지의 시간.",
    ),
    "sidebarFlyoutDesc": MessageLookupByLibrary.simpleMessage("탐색 호버 카드 표시"),
    "sidebarFlyoutEntries": MessageLookupByLibrary.simpleMessage("표시 항목"),
    "sidebarFlyoutOutsideTools": MessageLookupByLibrary.simpleMessage(
      "“도구” 페이지 외에서만 표시",
    ),
    "sidebarToggle": MessageLookupByLibrary.simpleMessage("사이드바 토글"),
    "silentLaunch": MessageLookupByLibrary.simpleMessage("백그라운드 시작"),
    "silentLaunchDesc": MessageLookupByLibrary.simpleMessage(
      "화면을 열지 않고 백그라운드에서 실행",
    ),
    "size": MessageLookupByLibrary.simpleMessage("크기"),
    "skipDomain": MessageLookupByLibrary.simpleMessage("제외 도메인"),
    "skipDomainDesc": MessageLookupByLibrary.simpleMessage(
      "이 목록의 도메인은 식별하지 않고 그대로 통과시킵니다",
    ),
    "skipDstAddress": MessageLookupByLibrary.simpleMessage("제외 목적지 IP"),
    "skipDstAddressDesc": MessageLookupByLibrary.simpleMessage(
      "이 IP로 가는 연결은 식별하지 않습니다",
    ),
    "skipLocalAuth": MessageLookupByLibrary.simpleMessage("로컬 인증 건너뛰기"),
    "skipLocalAuthDesc": MessageLookupByLibrary.simpleMessage(
      "로컬 기기 무인증 프록시 접근 허용",
    ),
    "skipSrcAddress": MessageLookupByLibrary.simpleMessage("제외 출발지 IP"),
    "skipSrcAddressDesc": MessageLookupByLibrary.simpleMessage(
      "이 IP에서 온 연결은 식별하지 않습니다",
    ),
    "slow": MessageLookupByLibrary.simpleMessage("느림"),
    "smartAutoStop": MessageLookupByLibrary.simpleMessage("스마트 자동 정지"),
    "smartAutoStopDesc": MessageLookupByLibrary.simpleMessage(
      "지정된 네트워크 연결 시 프록시 서비스 정지",
    ),
    "smartAutoStopServiceRunning": MessageLookupByLibrary.simpleMessage(
      "스마트 자동 정지 서비스 실행 중",
    ),
    "smartDelayLaunch": MessageLookupByLibrary.simpleMessage("지연 시작"),
    "smartDelayLaunchDesc": MessageLookupByLibrary.simpleMessage(
      "네트워크 연결 완료 후 시작",
    ),
    "smartNetwork": MessageLookupByLibrary.simpleMessage("네트워크별 기록 분리"),
    "smartNetworkDesc": MessageLookupByLibrary.simpleMessage(
      "집 Wi-Fi와 모바일 데이터 기록을 따로 유지",
    ),
    "smartSensitivity": MessageLookupByLibrary.simpleMessage("전환 민감도"),
    "smartSensitivityActive": MessageLookupByLibrary.simpleMessage("민감"),
    "smartSensitivityActiveDesc": MessageLookupByLibrary.simpleMessage(
      "더 좋은 노드가 있으면 빨리 전환",
    ),
    "smartSensitivityBalanced": MessageLookupByLibrary.simpleMessage("균형"),
    "smartSensitivityBalancedDesc": MessageLookupByLibrary.simpleMessage(
      "대부분의 네트워크에 권장",
    ),
    "smartSensitivityLazy": MessageLookupByLibrary.simpleMessage("둔감"),
    "smartSensitivityLazyDesc": MessageLookupByLibrary.simpleMessage(
      "거의 바꾸지 않고 확실히 좋을 때만",
    ),
    "smartTakeover": MessageLookupByLibrary.simpleMessage("스마트 인수"),
    "smartTakeoverDesc": MessageLookupByLibrary.simpleMessage(
      "자동 그룹이 단발 최속이 아닌 7일 건강도로 선택",
    ),
    "sniffHost": MessageLookupByLibrary.simpleMessage("스니핑 호스트"),
    "sniffer": MessageLookupByLibrary.simpleMessage("스니퍼"),
    "snifferAddressHint": MessageLookupByLibrary.simpleMessage("줄당 1개 주소"),
    "snifferDesc": MessageLookupByLibrary.simpleMessage("도메인 스니핑 설정 변경"),
    "snifferDomainHint": MessageLookupByLibrary.simpleMessage("줄당 1개 도메인"),
    "snifferPorts": MessageLookupByLibrary.simpleMessage("포트"),
    "snifferPortsHint": MessageLookupByLibrary.simpleMessage(
      "예: 80, 8080-8880",
    ),
    "snifferStatus": MessageLookupByLibrary.simpleMessage("상태"),
    "snifferStatusDesc": MessageLookupByLibrary.simpleMessage("스니핑 서비스 활성화"),
    "socksPort": MessageLookupByLibrary.simpleMessage("Socks 포트"),
    "sort": MessageLookupByLibrary.simpleMessage("정렬"),
    "source": MessageLookupByLibrary.simpleMessage("출처"),
    "sourceIp": MessageLookupByLibrary.simpleMessage("출발지 IP"),
    "specialProxy": MessageLookupByLibrary.simpleMessage("특수 프록시"),
    "specialRules": MessageLookupByLibrary.simpleMessage("특수 규칙"),
    "speedTest": MessageLookupByLibrary.simpleMessage("속도 테스트"),
    "speedTestAgain": MessageLookupByLibrary.simpleMessage("다시 측정"),
    "speedTestChangeOutbound": MessageLookupByLibrary.simpleMessage("아웃바운드 변경"),
    "speedTestClearHistoryTip": MessageLookupByLibrary.simpleMessage(
      "모든 측정 기록을 삭제할까요?",
    ),
    "speedTestConnecting": MessageLookupByLibrary.simpleMessage("연결 중"),
    "speedTestConnections": MessageLookupByLibrary.simpleMessage("연결 방식"),
    "speedTestConnectionsDesc": m124,
    "speedTestCoreStopped": MessageLookupByLibrary.simpleMessage(
      "미실행 · 직접 연결 측정",
    ),
    "speedTestCredit": MessageLookupByLibrary.simpleMessage(
      "속도 테스트 서버는 공개된 제3자가 제공합니다. Apple, Cloudflare, Speedtest by Ookla에 감사드립니다.",
    ),
    "speedTestDataUsed": MessageLookupByLibrary.simpleMessage("사용 데이터"),
    "speedTestDuration": MessageLookupByLibrary.simpleMessage("측정 시간"),
    "speedTestErrorBlocked": MessageLookupByLibrary.simpleMessage(
      "속도 테스트를 사용할 수 없음",
    ),
    "speedTestErrorBlockedDesc": m125,
    "speedTestErrorNetworkDesc": MessageLookupByLibrary.simpleMessage(
      "아웃바운드를 사용할 수 있는지 확인한 후 다시 시도하세요.",
    ),
    "speedTestErrorRejected": MessageLookupByLibrary.simpleMessage(
      "규칙에 의해 차단됨",
    ),
    "speedTestErrorRejectedDesc": MessageLookupByLibrary.simpleMessage(
      "현재 규칙이 측정 도메인을 REJECT로 보냅니다. 다른 아웃바운드를 선택한 후 다시 시도하세요.",
    ),
    "speedTestErrorTimeout": MessageLookupByLibrary.simpleMessage(
      "속도 테스트 시간 초과",
    ),
    "speedTestErrorUnavailable": MessageLookupByLibrary.simpleMessage(
      "속도 테스트 서비스에 연결할 수 없음",
    ),
    "speedTestExitNode": MessageLookupByLibrary.simpleMessage("출구 노드"),
    "speedTestFollowRules": MessageLookupByLibrary.simpleMessage("규칙 따르기"),
    "speedTestHistory": MessageLookupByLibrary.simpleMessage("측정 기록"),
    "speedTestHistoryEmpty": MessageLookupByLibrary.simpleMessage(
      "측정 기록이 없습니다",
    ),
    "speedTestHistoryRetention": MessageLookupByLibrary.simpleMessage(
      "14일간 보관",
    ),
    "speedTestJitter": MessageLookupByLibrary.simpleMessage("지터"),
    "speedTestLoadedLatency": MessageLookupByLibrary.simpleMessage("부하 지연"),
    "speedTestManual": MessageLookupByLibrary.simpleMessage("수동 지정"),
    "speedTestMobileDataTip": MessageLookupByLibrary.simpleMessage(
      "모바일 데이터를 사용 중입니다. 1회 측정에 수백 MB가 사용될 수 있습니다. 계속할까요?",
    ),
    "speedTestMultiThread": MessageLookupByLibrary.simpleMessage("다중"),
    "speedTestOutbound": MessageLookupByLibrary.simpleMessage("아웃바운드"),
    "speedTestPacketLoss": MessageLookupByLibrary.simpleMessage("패킷 손실"),
    "speedTestProbing": MessageLookupByLibrary.simpleMessage("아웃바운드 확인 중…"),
    "speedTestProtocol": MessageLookupByLibrary.simpleMessage("프로토콜"),
    "speedTestProtocolDesc": MessageLookupByLibrary.simpleMessage(
      "HTTP/3는 QUIC(UDP)를 사용하며, 사용할 수 없으면 HTTP/2로, HTTP/2도 안 되면 HTTP/1.1로 전환합니다",
    ),
    "speedTestProtocolFallback": m126,
    "speedTestQuality": MessageLookupByLibrary.simpleMessage("네트워크 품질"),
    "speedTestReady": MessageLookupByLibrary.simpleMessage("준비 완료"),
    "speedTestRealtime": MessageLookupByLibrary.simpleMessage("실시간 속도"),
    "speedTestResponsiveness": MessageLookupByLibrary.simpleMessage("응답성"),
    "speedTestRoute": MessageLookupByLibrary.simpleMessage("라우팅 규칙"),
    "speedTestServer": MessageLookupByLibrary.simpleMessage("측정 서버"),
    "speedTestServerAutoDesc": MessageLookupByLibrary.simpleMessage(
      "Speedtest 서버 자동 선택",
    ),
    "speedTestSettings": MessageLookupByLibrary.simpleMessage("측정 설정"),
    "speedTestSingleThread": MessageLookupByLibrary.simpleMessage("단일"),
    "speedTestStart": MessageLookupByLibrary.simpleMessage("측정 시작"),
    "speedTestStreams": m127,
    "speedTestSwitchProvider": m128,
    "speedTestUseSystemDns": MessageLookupByLibrary.simpleMessage(
      "시스템 DNS로 확인",
    ),
    "speedTestUseSystemDnsDesc": MessageLookupByLibrary.simpleMessage(
      "켜면 선택한 속도 테스트 서버를 항상 시스템 DNS로 확인합니다. 경우에 따라 유용합니다",
    ),
    "spinningCircle": MessageLookupByLibrary.simpleMessage("스피닝 서클"),
    "spinningLines": MessageLookupByLibrary.simpleMessage("스핀 라인"),
    "squareCircle": MessageLookupByLibrary.simpleMessage("스퀘어 서클"),
    "stackMode": MessageLookupByLibrary.simpleMessage("스택 모드"),
    "stageAttention": MessageLookupByLibrary.simpleMessage("확인 필요"),
    "stageDns": MessageLookupByLibrary.simpleMessage("DNS"),
    "stageExit": MessageLookupByLibrary.simpleMessage("출구 / 대상"),
    "stageFailed": MessageLookupByLibrary.simpleMessage("여기서 실패"),
    "stageGroup": MessageLookupByLibrary.simpleMessage("정책 그룹"),
    "stageNode": MessageLookupByLibrary.simpleMessage("노드 / 실제 체인"),
    "stageOk": MessageLookupByLibrary.simpleMessage("정상"),
    "stageProcess": MessageLookupByLibrary.simpleMessage("프로세스 / 앱"),
    "stageRule": MessageLookupByLibrary.simpleMessage("규칙"),
    "stageUnknown": MessageLookupByLibrary.simpleMessage("증거 없음"),
    "standard": MessageLookupByLibrary.simpleMessage("표준"),
    "start": MessageLookupByLibrary.simpleMessage("시작"),
    "startSwitchOffLabel": MessageLookupByLibrary.simpleMessage("꺼짐 텍스트"),
    "startSwitchOnLabel": MessageLookupByLibrary.simpleMessage("켜짐 텍스트"),
    "startSwitchOutlined": MessageLookupByLibrary.simpleMessage("외곽선"),
    "startSwitchPersonalized": MessageLookupByLibrary.simpleMessage("맞춤 표시"),
    "startSwitchStyle": MessageLookupByLibrary.simpleMessage("스타일"),
    "startSwitchTonal": MessageLookupByLibrary.simpleMessage("틴트"),
    "startTest": MessageLookupByLibrary.simpleMessage("지연 시간 테스트"),
    "startVpn": MessageLookupByLibrary.simpleMessage("시작 중..."),
    "status": MessageLookupByLibrary.simpleMessage("상태"),
    "statusDesc": MessageLookupByLibrary.simpleMessage("끄면 시스템 DNS를 사용합니다"),
    "stop": MessageLookupByLibrary.simpleMessage("정지"),
    "stopVpn": MessageLookupByLibrary.simpleMessage("정지 중..."),
    "storageAuditFailed": MessageLookupByLibrary.simpleMessage(
      "측정에 실패했습니다. 다시 시도하세요.",
    ),
    "storageAuditing": MessageLookupByLibrary.simpleMessage("저장 공간 측정 중…"),
    "storageCatGeo": MessageLookupByLibrary.simpleMessage("Geo 데이터"),
    "storageCatIconCache": MessageLookupByLibrary.simpleMessage("아이콘 캐시"),
    "storageCatLogs": MessageLookupByLibrary.simpleMessage("로그"),
    "storageCatOther": MessageLookupByLibrary.simpleMessage("기타 데이터"),
    "storageCatProfiles": MessageLookupByLibrary.simpleMessage("프로필"),
    "storageCatProviders": MessageLookupByLibrary.simpleMessage("프로바이더 파일"),
    "storageCatScripts": MessageLookupByLibrary.simpleMessage("스크립트"),
    "storageCatSnapshots": MessageLookupByLibrary.simpleMessage("복구 스냅샷"),
    "storageCatTemp": MessageLookupByLibrary.simpleMessage("임시 파일"),
    "storageCleared": m129,
    "storageClearing": MessageLookupByLibrary.simpleMessage("지우는 중…"),
    "storageEmpty": MessageLookupByLibrary.simpleMessage(
      "아직 측정할 저장 공간 사용량이 없습니다",
    ),
    "storageTotal": MessageLookupByLibrary.simpleMessage("합계"),
    "storageUsage": MessageLookupByLibrary.simpleMessage("저장 공간 구성"),
    "storageUsageDesc": MessageLookupByLibrary.simpleMessage(
      "항목별 용량, 캐시 삭제 가능",
    ),
    "storeFix": MessageLookupByLibrary.simpleMessage("스토어 복구"),
    "storeFixDesc": MessageLookupByLibrary.simpleMessage(
      "Google Play 스토어 다운로드 오류 복구",
    ),
    "strictRoute": MessageLookupByLibrary.simpleMessage("엄격한 라우팅"),
    "strictRouteDesc": MessageLookupByLibrary.simpleMessage(
      "TUN 엄격한 라우팅 모드 사용",
    ),
    "subRule": MessageLookupByLibrary.simpleMessage("하위 규칙"),
    "subdomains": MessageLookupByLibrary.simpleMessage("하위 도메인"),
    "submit": MessageLookupByLibrary.simpleMessage("제출"),
    "subscriptionRemaining": MessageLookupByLibrary.simpleMessage("구독 잔여량"),
    "success": MessageLookupByLibrary.simpleMessage("성공"),
    "switchLabel": MessageLookupByLibrary.simpleMessage("스위치"),
    "switchToDomesticIp": MessageLookupByLibrary.simpleMessage("국내 IP 가져오기"),
    "sync": MessageLookupByLibrary.simpleMessage("동기화"),
    "syncAll": MessageLookupByLibrary.simpleMessage("모두 동기화"),
    "syncDelayAnimation": MessageLookupByLibrary.simpleMessage(
      "다른 페이지에 애니메이션 동기화",
    ),
    "syncFailed": MessageLookupByLibrary.simpleMessage(
      "동기화에 실패했습니다. 네트워크와 WebDAV 주소, 사용자 이름, 비밀번호를 확인한 뒤 다시 시도하세요.",
    ),
    "system": MessageLookupByLibrary.simpleMessage("시스템"),
    "systemApp": MessageLookupByLibrary.simpleMessage("시스템 앱"),
    "systemDns": MessageLookupByLibrary.simpleMessage("DNS"),
    "systemExplicitAdapt": MessageLookupByLibrary.simpleMessage("적응형 경로"),
    "systemExplicitAdaptDesc": MessageLookupByLibrary.simpleMessage(
      "트래픽이 멈추면 즉시 확인하고, 그 트래픽을 실은 수동 그룹만 전환합니다. 서로 다른 확인 주소에서 두 번 실패해야 하며, 그 뒤에 멈춘 연결이 해제됩니다. 자동 그룹은 더 이상 직접 연결로 폴백할 수 없습니다. 구독은 편집되지 않습니다.",
    ),
    "systemExplicitApplyState": MessageLookupByLibrary.simpleMessage(
      "설정 적용 미확인",
    ),
    "systemExplicitApplyUnconfirmed": m130,
    "systemExplicitBlockAds": MessageLookupByLibrary.simpleMessage("광고 차단"),
    "systemExplicitBlockAdsDesc": MessageLookupByLibrary.simpleMessage(
      "기본적으로 꺼져 있습니다. Mihomo의 GEOSITE category-ads-all 카테고리로 광고 도메인을 거부합니다. 프로필에서 같은 카테고리의 광고 규칙만 교체하고, 관련 없는 규칙은 그대로 둡니다.",
    ),
    "systemExplicitBlockTunUdp": MessageLookupByLibrary.simpleMessage(
      "VPN 안의 모든 UDP 차단",
    ),
    "systemExplicitBlockTunUdpDesc": MessageLookupByLibrary.simpleMessage(
      "기본적으로 꺼져 있습니다. 라우팅 모드와 관계없이 이 앱의 TUN으로 들어오는 IPv4/IPv6 UDP(UDP DNS 포함)를 버립니다. 통화, 동영상, QUIC, 게임, DNS가 실패할 수 있습니다. TCP/TLS, 위장 트래픽, VPN 밖의 트래픽은 해당되지 않습니다. VPN이 중지되어 있으면 동작하지 않습니다.",
    ),
    "systemExplicitBlockWebRtc": MessageLookupByLibrary.simpleMessage(
      "WebRTC/STUN/TURN 차단",
    ),
    "systemExplicitBlockWebRtcDesc": MessageLookupByLibrary.simpleMessage(
      "기본적으로 꺼져 있습니다. stun/turn이 포함된 호스트 이름과 Google STUN을 도메인으로 거부하고, UDP 3478-3480, 5349-5355, 19302-19305도 거부합니다. 통화에 지장이 생길 수 있습니다. 위장 트래픽은 해당되지 않으므로 모든 WebRTC를 차단할 수는 없습니다.",
    ),
    "systemExplicitChinaDirect": MessageLookupByLibrary.simpleMessage(
      "중국 IP와 도메인 직접 연결",
    ),
    "systemExplicitChinaDirectDesc": MessageLookupByLibrary.simpleMessage(
      "Mihomo의 GEOIP/GEOSITE 중국 규칙을 사용합니다. 프로필에서 같은 카테고리의 중국 IP/도메인 규칙만 교체하고, 관련 없는 규칙은 그대로 둡니다.",
    ),
    "systemExplicitDirectExceptionModeDesc":
        MessageLookupByLibrary.simpleMessage(
          "중국 직접 연결, LAN 직접 연결은 규칙 모드에서만 동작합니다. 전역/직접 라우팅과는 상충합니다. 전환하면 저장된 선택이 복원됩니다. 차단 옵션은 모든 모드에서 동작하며 영향을 받지 않습니다.",
        ),
    "systemExplicitExceptionsInactive": MessageLookupByLibrary.simpleMessage(
      "직접 연결 예외가 이 모드에서 활성화되지 않았습니다",
    ),
    "systemExplicitExceptionsInactiveDesc":
        MessageLookupByLibrary.simpleMessage(
          "중국 직접 연결, LAN 직접 연결은 규칙 모드에서만 적용됩니다. 차단 옵션(개인정보, WebRTC, 광고)은 모든 모드에서 활성 상태를 유지합니다.",
        ),
    "systemExplicitInactive": MessageLookupByLibrary.simpleMessage(
      "라우팅 옵션이 활성화되지 않았습니다",
    ),
    "systemExplicitInactiveDesc": MessageLookupByLibrary.simpleMessage(
      "현재 모드는 이 규칙들을 우회합니다. 저장된 선택은 규칙 모드에서 다시 적용됩니다. 알림 개인정보는 계속 활성화됩니다.",
    ),
    "systemExplicitInterceptionActive": MessageLookupByLibrary.simpleMessage(
      "이 모드에서 차단이 활성화되어 있습니다",
    ),
    "systemExplicitInterceptionActiveDesc":
        MessageLookupByLibrary.simpleMessage(
          "개인정보, WebRTC, 광고 차단은 전역/직접 모드에서도 계속 동작합니다.",
        ),
    "systemExplicitIntro": MessageLookupByLibrary.simpleMessage(
      "스크립트와 프로필 뒤에 적용되며 프로필 자체는 편집하지 않습니다. 라우팅 옵션은 전역 또는 직접 모드에서 일시 중지되고, 저장된 선택은 규칙 모드에서 다시 적용됩니다.",
    ),
    "systemExplicitLanDirect": MessageLookupByLibrary.simpleMessage(
      "LAN IP와 도메인 직접 연결",
    ),
    "systemExplicitLanDirectDesc": MessageLookupByLibrary.simpleMessage(
      "사설, 루프백, 링크 로컬 범위와 .local, .lan, home.arpa에 일치합니다. 직접 트래픽은 프록시를 우회합니다.",
    ),
    "systemExplicitLastSwitch": MessageLookupByLibrary.simpleMessage("마지막 전환"),
    "systemExplicitLimits": MessageLookupByLibrary.simpleMessage(
      "DNS 및 VPN 연결 해제 제한",
    ),
    "systemExplicitLimitsDesc": MessageLookupByLibrary.simpleMessage(
      "DNS는 이 앱의 TUN을 경유하고 코어 DNS 하이재킹으로 처리되는 트래픽에 대해서만 다뤄집니다. 시스템 VPN 제외/우회와 앱이 암호화한 DoH/DoT는 일괄적으로 보장되지 않습니다. VPN 연결 해제 잠금은 Android 시스템 VPN 설정에서 활성화해야 합니다(제공되는 경우 \'항상 사용\'과 \'VPN 없이 연결 차단\'). 이 앱이 시스템 잠금을 강제할 수는 없습니다.",
    ),
    "systemExplicitNoneYet": MessageLookupByLibrary.simpleMessage("아직 없음"),
    "systemExplicitPrivacy": MessageLookupByLibrary.simpleMessage("개인정보"),
    "systemExplicitPrivacyDesc": MessageLookupByLibrary.simpleMessage(
      "알림에서 프로필 이름을 숨기고 로컬 검색을 차단합니다.",
    ),
    "systemExplicitRecommend": MessageLookupByLibrary.simpleMessage("추천 조합"),
    "systemExplicitRecommendAlreadyOn": MessageLookupByLibrary.simpleMessage(
      "추천 조합이 이미 완전히 활성화되어 있습니다",
    ),
    "systemExplicitRecommendDesc": MessageLookupByLibrary.simpleMessage(
      "한 번의 탭으로 추천 조합을 켭니다: 개인정보 보호, 일반적인 WebRTC 유출 차단, 광고 차단. 다른 옵션은 현재 상태를 유지합니다. 시스템 DNS 자동 설정은 \'설정 → 네트워크\'에 있으며 데스크톱에서만 적용됩니다.",
    ),
    "systemExplicitRecommendEnabled": MessageLookupByLibrary.simpleMessage(
      "추천 조합이 활성화되었습니다",
    ),
    "systemExplicitRuleModeDesc": MessageLookupByLibrary.simpleMessage(
      "이 옵션에는 규칙 모드가 필요합니다. 전환하면 저장된 명시적 라우팅 선택이 복원됩니다.",
    ),
    "systemExplicitRuleModeNotApplied": MessageLookupByLibrary.simpleMessage(
      "규칙 모드가 적용되지 않았습니다. 옵션이 활성화되지 않았습니다.",
    ),
    "systemExplicitRuleModeTitle": MessageLookupByLibrary.simpleMessage(
      "규칙 모드로 전환할까요?",
    ),
    "systemExplicitSubtitle": MessageLookupByLibrary.simpleMessage(
      "적응형 경로, 개인정보, 중국 직접 연결",
    ),
    "systemExplicitSwitch": MessageLookupByLibrary.simpleMessage("전환"),
    "systemExplicitTitle": MessageLookupByLibrary.simpleMessage("중국 적응"),
    "systemExplicitTurnOnRecommended": MessageLookupByLibrary.simpleMessage(
      "추천 조합 켜기",
    ),
    "systemFont": MessageLookupByLibrary.simpleMessage("시스템 글꼴"),
    "systemProxy": MessageLookupByLibrary.simpleMessage("시스템 프록시"),
    "systemProxyDesc": MessageLookupByLibrary.simpleMessage("TUN과 함께 켜는 것이 기본"),
    "systemProxyRecovered": MessageLookupByLibrary.simpleMessage(
      "비정상 종료로 남은 시스템 프록시를 해제했습니다",
    ),
    "tailscale": MessageLookupByLibrary.simpleMessage("Tailscale"),
    "tailscaleAcceptRoutes": MessageLookupByLibrary.simpleMessage("서브넷 경로 수락"),
    "tailscaleAcceptRoutesConflictNote": MessageLookupByLibrary.simpleMessage(
      "\'서브넷 경로 수락\'이 켜져 있고 \'사설 네트워크 우회\'도 켜져 있습니다: 사설 서브넷 경로가 우회되어 도달하지 못할 수 있습니다.",
    ),
    "tailscaleAcceptRoutesDesc": MessageLookupByLibrary.simpleMessage(
      "기기 뒤의 네트워크에 도달합니다. 기본값은 꺼짐입니다.",
    ),
    "tailscaleAdvanced": MessageLookupByLibrary.simpleMessage("고급"),
    "tailscaleApplyFailed": m131,
    "tailscaleAuthKey": MessageLookupByLibrary.simpleMessage("인증 키"),
    "tailscaleAuthKeyDesc": MessageLookupByLibrary.simpleMessage(
      "대체 로그인 방법이며, 필요한 경우는 드뭅니다.",
    ),
    "tailscaleAuthKeyEmpty": MessageLookupByLibrary.simpleMessage(
      "먼저 인증 키를 붙여넣은 뒤 스위치를 켜세요. 만드는 위치는 가이드(ⓘ)에 나와 있습니다.",
    ),
    "tailscaleAuthKeyFormatWarn": MessageLookupByLibrary.simpleMessage(
      "Tailscale 인증 키(tskey-auth-...)처럼 보이지 않습니다. 그대로 저장했습니다. 연결에 실패하면 키를 확인하세요.",
    ),
    "tailscaleAuthKeyHint": MessageLookupByLibrary.simpleMessage(
      "인증 키 붙여넣기(tskey-auth-...)",
    ),
    "tailscaleAuthKeyRetired": MessageLookupByLibrary.simpleMessage(
      "저장된 Auth Key는 폐기되어 다시 전송되지 않습니다. 브라우저로 로그인하거나 키를 다시 저장하세요.",
    ),
    "tailscaleCanExitNode": MessageLookupByLibrary.simpleMessage(
      "출구 노드가 될 수 있음",
    ),
    "tailscaleChangeReconnect": MessageLookupByLibrary.simpleMessage(
      "이 설정을 바꾸면 Tailscale이 재연결됩니다.",
    ),
    "tailscaleChangeReconnectTitle": MessageLookupByLibrary.simpleMessage(
      "다시 연결할까요?",
    ),
    "tailscaleChangeRelogin": MessageLookupByLibrary.simpleMessage(
      "이 설정을 바꾸면 Tailscale이 재연결되고 다시 로그인해야 합니다.",
    ),
    "tailscaleConnectingHint": MessageLookupByLibrary.simpleMessage(
      "tailnet에 연결 중...",
    ),
    "tailscaleControlCustom": MessageLookupByLibrary.simpleMessage(
      "사용자 지정(아래에서 URL 설정)",
    ),
    "tailscaleControlOfficial": MessageLookupByLibrary.simpleMessage(
      "공식(Tailscale)",
    ),
    "tailscaleControlOfflineHint": MessageLookupByLibrary.simpleMessage(
      "제어 평면에 아직 도달하지 못해 이 기기는 실제로 연결되지 않았고 출구 노드도 적용되지 않았습니다. 인터넷 트래픽은 그동안 프록시 경로를 사용합니다. 회복되지 않으면 다시 로그인하세요.",
    ),
    "tailscaleControlServer": MessageLookupByLibrary.simpleMessage("제어 서버"),
    "tailscaleControlUrl": MessageLookupByLibrary.simpleMessage("제어 서버 URL"),
    "tailscaleControlUrlDesc": MessageLookupByLibrary.simpleMessage(
      "로그인 서버. 기본값은 공식입니다.",
    ),
    "tailscaleCurrentExitNode": MessageLookupByLibrary.simpleMessage(
      "현재 출구 노드",
    ),
    "tailscaleDesc": MessageLookupByLibrary.simpleMessage("내 tailnet에 참여"),
    "tailscaleDisableConfirm": MessageLookupByLibrary.simpleMessage(
      "이 기기는 tailnet에서 연결 해제됩니다. 설정과 로그인은 다음을 위해 유지됩니다.",
    ),
    "tailscaleDisableConfirmTitle": MessageLookupByLibrary.simpleMessage(
      "Tailscale을 끌까요?",
    ),
    "tailscaleEnable": MessageLookupByLibrary.simpleMessage("Tailscale에 연결"),
    "tailscaleEnableDesc": MessageLookupByLibrary.simpleMessage(
      "내 기기 네트워크에 참여합니다. 기본값은 꺼짐입니다.",
    ),
    "tailscaleEphemeral": MessageLookupByLibrary.simpleMessage("임시 기기"),
    "tailscaleEphemeralDesc": MessageLookupByLibrary.simpleMessage(
      "기본값은 꺼짐이며 기기가 유지됩니다. 그대로 두세요.",
    ),
    "tailscaleExitActiveDesc": m132,
    "tailscaleExitDialFailingDesc": MessageLookupByLibrary.simpleMessage(
      "출구가 적용되지 않았습니다: 출구를 거치는 연결이 계속 실패합니다. 프런트 프록시와 네트워크를 확인하거나, 없음을 선택해 프록시 라우팅으로 돌아가세요.",
    ),
    "tailscaleExitGrantGuideAction": MessageLookupByLibrary.simpleMessage(
      "권한 복사하기 (기기 이름 입력됨)",
    ),
    "tailscaleExitNode": MessageLookupByLibrary.simpleMessage("출구 노드"),
    "tailscaleExitNodeAllowLan": MessageLookupByLibrary.simpleMessage(
      "출구 노드: LAN 접근 허용",
    ),
    "tailscaleExitNodeAllowLanDesc": MessageLookupByLibrary.simpleMessage(
      "로컬 네트워크에 계속 도달할 수 있습니다. 기본값은 켜짐입니다.",
    ),
    "tailscaleExitNodeClear": MessageLookupByLibrary.simpleMessage(
      "저장된 출구 노드 지우기",
    ),
    "tailscaleExitNodeDesc": MessageLookupByLibrary.simpleMessage(
      "선택 사항. 인터넷 트래픽을 프록시 대신 내 tailnet 기기 중 하나로 내보냅니다",
    ),
    "tailscaleExitNodeManual": MessageLookupByLibrary.simpleMessage("직접 입력"),
    "tailscaleExitNodeManualHint": MessageLookupByLibrary.simpleMessage(
      "기기 이름 또는 tailnet IP",
    ),
    "tailscaleExitNodeMismatch": MessageLookupByLibrary.simpleMessage(
      "저장된 출구 노드는 현재 사용 중인 것이 아닙니다.",
    ),
    "tailscaleExitNodeNoDevice": MessageLookupByLibrary.simpleMessage(
      "사용할 수 있는 기기가 없습니다",
    ),
    "tailscaleExitNodeNone": MessageLookupByLibrary.simpleMessage(
      "없음(tailnet 접근만)",
    ),
    "tailscaleExitNodeNoneReason": MessageLookupByLibrary.simpleMessage(
      "아직 온라인 기기 중 출구 노드로 승인된 것이 없습니다. Tailscale 관리 콘솔(Machines, Edit route settings, Use as exit node)에서 하나를 승인한 뒤 다시 확인하세요.",
    ),
    "tailscaleExitNodeNotConnected": MessageLookupByLibrary.simpleMessage(
      "출구 노드 기기를 보려면 먼저 연결하세요",
    ),
    "tailscaleExitNodeSwitching": MessageLookupByLibrary.simpleMessage(
      "전환 중...",
    ),
    "tailscaleExitNotGrantedDesc": MessageLookupByLibrary.simpleMessage(
      "출구가 적용되지 않았습니다: tailnet 정책이 이 기기에 출구를 통한 인터넷(autogroup:internet)을 허용하지 않아 출구 경로가 도달하지 않습니다. Tailscale 관리 콘솔에서 출구 기기의 Use as exit node가 켜져 있는지 확인하고, Access controls에 목적지가 autogroup:internet인 grant를 추가하세요. 허용되면 자동으로 적용되며, 그전까지는 프록시 라우팅입니다.",
    ),
    "tailscaleExitPausedDesc": MessageLookupByLibrary.simpleMessage(
      "출구 노드가 선택됐지만 Tailscale이 연결되지 않았습니다: 인터넷 트래픽은 당분간 프록시 라우팅을 사용하고, 연결되면 출구 노드를 거칩니다.",
    ),
    "tailscaleExitRelayUnreachableDesc": MessageLookupByLibrary.simpleMessage(
      "릴레이에 연결할 수 없어 출구가 적용되지 않았습니다: 프런트 프록시와 네트워크를 확인하세요(다른 프런트 노드나 네트워크 시도). 릴레이가 복구되면 자동으로 출구를 거칩니다.",
    ),
    "tailscaleExitUnverifiedDesc": m133,
    "tailscaleFrontProxy": MessageLookupByLibrary.simpleMessage("전치 프록시"),
    "tailscaleFrontProxyAuto": MessageLookupByLibrary.simpleMessage(
      "자동(기본 프록시 그룹)",
    ),
    "tailscaleFrontProxyDesc": MessageLookupByLibrary.simpleMessage(
      "서버에 도달하는 방식. 기본값을 그대로 두세요.",
    ),
    "tailscaleFrontProxyDirect": MessageLookupByLibrary.simpleMessage(
      "직접(전치 프록시 없음)",
    ),
    "tailscaleFrontProxyDirectFirst": MessageLookupByLibrary.simpleMessage(
      "직접 우선, 프록시 대체(기본값)",
    ),
    "tailscaleGroupLogin": MessageLookupByLibrary.simpleMessage("로그인"),
    "tailscaleGroupRouting": MessageLookupByLibrary.simpleMessage("라우팅"),
    "tailscaleGroupSelf": MessageLookupByLibrary.simpleMessage("이 기기"),
    "tailscaleGuideAcceptRoutesBody": MessageLookupByLibrary.simpleMessage(
      "무엇인가요: 다른 기기가 공유하는 전체 로컬 네트워크(예: 집 컴퓨터를 통한 집 LAN)에 이 기기가 도달할 수 있는지입니다.\n기본값: 꺼짐. 다른 기기에 서브넷 공유를 설정한 경우에만 켜세요.\n사용법: 1. 공유하는 기기에서 서브넷 경로를 광고하세요. 2. 관리 콘솔의 Machines에서 경로를 승인하세요. 3. 여기서 이 스위치를 켜세요.\n바뀌는 점: 공유 서브넷의 주소에 이 기기에서 도달할 수 있게 됩니다. 연결 중 변경하면 Tailscale이 재연결됩니다.\n자주 묻는 문제: 공유 네트워크가 여전히 응답하지 않으면 경로가 승인됐는지, 공유 기기가 온라인인지 확인하세요. \'사설 네트워크 우회\'도 켜져 있으면 사설 서브넷 경로가 우회되어 도달하지 못할 수 있습니다 — 페이지가 이 조합을 경고합니다.",
    ),
    "tailscaleGuideAcceptRoutesTitle": MessageLookupByLibrary.simpleMessage(
      "서브넷 경로 수락",
    ),
    "tailscaleGuideControlServerBody": MessageLookupByLibrary.simpleMessage(
      "무엇인가요: 기기 네트워크를 조정하는 서버가 Tailscale 공식 서버인지, 직접 운영하는 서버(예: Headscale)인지입니다.\n기본값: 공식(Tailscale). 거의 모두가 그대로 둡니다.\n사용법: 행을 눌러 \'공식\'을 선택하거나, \'사용자 지정\'을 선택하고 서버가 제공하는 https 주소를 정확히 입력하세요.\n바뀌는 점: 서버를 바꾸면 재연결되고 그 서버에서 새로 로그인해야 합니다. 다른 서버의 기기는 보이지 않습니다.\n자주 묻는 문제: 주소가 틀리면 상태가 로그인 전에 멈춥니다 — \'공식\'으로 되돌리세요. 직접 운영하거나 신뢰하는 사용자 지정 서버만 사용하세요. 전체 기기 네트워크를 조정합니다.",
    ),
    "tailscaleGuideControlServerTitle": MessageLookupByLibrary.simpleMessage(
      "제어 서버",
    ),
    "tailscaleGuideCreateKeyBody": MessageLookupByLibrary.simpleMessage(
      "무엇인가요: 브라우저 대신 키를 사용하는 대체 로그인입니다. 대부분의 사람은 필요 없습니다.\n기본값: 비어 있음 — 브라우저 로그인이 일반적인 방법입니다.\n사용법: 1. login.tailscale.com에 로그인하세요. 2. Settings, Keys, Generate auth key 순으로 여세요. 3. Reusable을 켜고 Ephemeral을 끈 뒤 생성해 키를 복사하세요(한 번만 표시됩니다). 4. 여기로 돌아와 \'인증 키\'를 눌러 붙여넣고 확인하세요.\n바뀌는 점: 키를 저장하면 Tailscale이 재연결되고 그 키로 로그인합니다. 한 번 로그인하면 키는 폐기되어 다시 전송되지 않습니다. 다시 사용하려면 그때 다시 붙여넣으세요.\n자주 묻는 문제: 만료, 취소 또는 이미 사용한 키는 상태를 \'로그인 필요\'에 머물게 합니다 — 브라우저로 로그인하거나 새 키를 생성하세요. 키는 이 기기에만 암호화되어 저장됩니다.",
    ),
    "tailscaleGuideCreateKeyTitle": MessageLookupByLibrary.simpleMessage(
      "대체 방법: 키로 로그인(드물게 필요)",
    ),
    "tailscaleGuideEphemeralBody": MessageLookupByLibrary.simpleMessage(
      "무엇인가요: 이 기기가 기기 목록에서 임시 기기인지입니다.\n기본값: 꺼짐 — 기기가 유지되며, 내 전화나 컴퓨터에는 이것이 맞습니다. 꺼 둔 상태로 두세요.\n사용법: 나중에 정리하고 싶지 않은 일회용 기기에만 켜세요. 스위치를 누르고 재연결을 확인하세요.\n바뀌는 점: 켜져 있으면 기기가 오프라인이 될 때 목록에서 사라지고, 재연결할 때마다 완전히 새 기기가 되어 다시 승인이 필요할 수 있습니다. 켜거나 끄면 재연결되고 새로 로그인해야 합니다.\n자주 묻는 문제: 이 기기가 계속 새 기기로 나타나 승인을 요구하면 이 스위치가 켜져 있을 가능성이 큽니다 — 끄고 한 번 더 로그인하세요.",
    ),
    "tailscaleGuideEphemeralTitle": MessageLookupByLibrary.simpleMessage(
      "임시 기기",
    ),
    "tailscaleGuideExitNodeAllowLanBody": MessageLookupByLibrary.simpleMessage(
      "무엇인가요: 출구 노드가 인터넷 트래픽을 운반하는 동안 이 기기가 로컬 네트워크(라우터 페이지, 프린터, NAS)에 직접 도달할 수 있는지입니다.\n기본값: 켜짐. 켜 둔 상태로 두세요.\n사용법: 상태 상세 페이지에서 출구 노드가 선택된 경우에만 의미가 있습니다. 로컬 주소까지 출구 노드를 거치게 하려면 그때만 끄세요.\n바뀌는 점: 꺼져 있으면 출구 노드가 활성화된 동안 로컬 기기에 도달하지 못할 수 있습니다. 연결 중 변경하면 Tailscale이 재연결됩니다.\n자주 묻는 문제: 출구 노드를 선택한 뒤 라우터 페이지가 열리지 않으면 이를 다시 켜세요. 출구 노드가 선택되지 않았으면 영향이 없습니다.",
    ),
    "tailscaleGuideExitNodeAllowLanTitle": MessageLookupByLibrary.simpleMessage(
      "출구 노드: LAN 접근 허용",
    ),
    "tailscaleGuideExitNodeBody": MessageLookupByLibrary.simpleMessage(
      "인터넷 트래픽을 내 기기 중 하나로 내보내려면: 1. 그 기기에서 \'Run as exit node\'를 켜세요. 2. 관리 콘솔의 Machines에서 그 기기의 Use as exit node를 승인하세요. 3. 여기서 \'출구 노드\'에서 그 기기를 선택하세요. \'없음\'을 선택하면 프록시 라우팅으로 돌아갑니다.\n권한이 없다고 나오면(접근 정책을 직접 바꾼 경우에만): Access controls에 이 기기만 허용하는 다음을 정확히 추가하세요: {\"src\": [\"this-device-name\"], \"dst\": [\"autogroup:internet\"], \"ip\": [\"*\"]} — 이름을 이 페이지에 표시된 기기 이름으로 바꾸고 저장하세요. 다른 것은 바뀌지 않습니다.\n데이터 흐름: 출구 노드를 선택하면 앱이 출구를 통해 공용 anycast 리졸버 주소(예: 1.1.1.1, 8.8.8.8)로 페이로드 없는 TCP 연결을 주기적으로 시도해 출구가 실제로 통하는지 확인합니다. 상대에게는 출구 기기의 주소만 보이고 트래픽 내용이나 도메인은 포함되지 않습니다. 출구를 선택하지 않으면 탐지하지 않습니다.",
    ),
    "tailscaleGuideExitNodeTitle": MessageLookupByLibrary.simpleMessage(
      "선택 사항: 출구 노드",
    ),
    "tailscaleGuideFrontProxyBody": MessageLookupByLibrary.simpleMessage(
      "무엇인가요: Tailscale 자체의 서버 연결(로그인과 릴레이)이 지나는 길입니다. 일반 트래픽이 어디로 가는지는 바뀌지 않습니다.\n기본값: 직접 우선, 프록시 대체. 먼저 직접 연결을 시도하고, 약 1초 안에 직접 연결되지 않으면 기본 프록시 그룹이 자동으로 이어받습니다. 먼저 연결되는 쪽이 사용되므로 로그인은 어느 쪽이든 동작합니다.\n사용법: 기본값을 그대로 두세요. 이유를 알 때만 바꾸세요: \'자동(기본 프록시 그룹)\'은 항상 기본 프록시 그룹을 타고, \'직접\'은 프록시를 전혀 사용하지 않으며, 그룹이나 노드를 선택하면 항상 그것을 탑니다. 행을 눌러 선택하세요. 연결 중 변경하면 Tailscale이 재연결됩니다.\n바뀌는 점: 상태 상세 페이지는 설정만이 아니라 실제로 사용 중인 길(직접, 또는 프록시 이름)을 보여줍니다. 직접 우선은 로그인이 더 빠를 수 있고, 직접 연결이 되면 Tailscale 자체 연결을 프록시에서 떼어 둡니다.\n자주 묻는 문제: 변경 후 \'로그인 필요\'나 \'연결 중\'에 멈추면 선택한 길로 서버에 도달할 수 없다는 뜻입니다 — \'직접 우선\'으로 되돌리세요. 직접 연결은 서버에 직접 도달할 수 없는 곳에서만 실패하며, 대체 경로는 바로 그 경우를 위한 것입니다.",
    ),
    "tailscaleGuideFrontProxyTitle": MessageLookupByLibrary.simpleMessage(
      "전치 프록시: Tailscale 자체의 연결 방식",
    ),
    "tailscaleGuideHostnameBody": MessageLookupByLibrary.simpleMessage(
      "무엇인가요: 기기 목록에 표시되는 이름이며 다른 기기가 이 기기에 도달할 때 사용하는 이름입니다.\n기본값: 플랫폼에 따른 자동(예: angelamihomo-android). 알아보기 쉬운 이름을 원하지 않으면 그대로 두세요.\n사용법: 행을 눌러 문자, 숫자, 하이픈(하이픈으로 시작하거나 끝나지 않음)으로 이름을 입력하고 확인하세요. 지우면 자동으로 돌아갑니다.\n바뀌는 점: 이름을 바꾸면 Tailscale이 재연결되고 새로 로그인해야 하며, 관리 콘솔에 새 항목으로 나타날 수 있습니다. 이전 항목은 거기서 삭제할 수 있습니다.\n자주 묻는 문제: 다른 기기가 이미 쓰는 이름에는 서버가 접미사를 붙입니다. 이후 이름으로 도달할 수 없으면 상태 상세 페이지에서 새 이름을 확인하세요.",
    ),
    "tailscaleGuideHostnameTitle": MessageLookupByLibrary.simpleMessage(
      "기기 이름",
    ),
    "tailscaleGuideLogoutBody": MessageLookupByLibrary.simpleMessage(
      "무엇인가요: 이 기기를 기기 네트워크에서 로그아웃합니다. 이 행은 연결 중에만 나타납니다.\n기본값: 설정할 것이 없습니다. 재시작해도 로그인은 유지됩니다.\n사용법: \'로그아웃\'을 누르고 확인하세요. 돌아오려면 스위치를 켜고 브라우저로 다시 로그인하세요.\n바뀌는 점: 이 기기가 연결 해제되고 다른 기기에서 도달할 수 없게 됩니다. 여기의 설정은 유지됩니다. 저장된 인증 키는 로그아웃 시 폐기되므로 기기를 몰래 다시 로그인시킬 수 없습니다.\n자주 묻는 문제: 일시적으로 연결을 끊는 데 로그아웃은 필요 없습니다 — 메인 스위치가 그 일을 하며 로그인도 유지합니다. 계정을 바꾸거나 기기를 다른 사람에게 넘길 때 \'로그아웃\'을 사용하세요.",
    ),
    "tailscaleGuideLogoutTitle": MessageLookupByLibrary.simpleMessage("로그아웃"),
    "tailscaleGuideMagicDnsBody": MessageLookupByLibrary.simpleMessage(
      "연결되면 주소 대신 기기 이름(예: my-pc.xxx.ts.net)을 사용하세요. 이름이 확인되지 않으면 관리 콘솔에서 MagicDNS가 켜져 있는지, 기기가 온라인인지 확인하세요.",
    ),
    "tailscaleGuideMagicDnsTitle": MessageLookupByLibrary.simpleMessage(
      "이름으로 기기에 도달",
    ),
    "tailscaleGuideOverviewSubtitle": MessageLookupByLibrary.simpleMessage(
      "3단계 연결 · 나머지는 기존 프록시 그대로 · 기본값 그대로 사용",
    ),
    "tailscaleGuideOverviewTitle": MessageLookupByLibrary.simpleMessage(
      "내 장치에 연결, 추가 앱 불필요",
    ),
    "tailscaleGuidePasteBody": MessageLookupByLibrary.simpleMessage(
      "1. Tailscale 스위치를 켜세요. 2. \'브라우저에서 열고 로그인\'을 눌러 Tailscale 계정으로 로그인하고 확인하세요. 3. 돌아와 \'연결됨\'을 기다리세요. 기기 이름과 라우팅은 자동이며 규칙을 쓸 필요가 없습니다. 내 기기는 Tailscale을 거치고, 나머지는 계속 프록시를 사용합니다.",
    ),
    "tailscaleGuidePasteTitle": MessageLookupByLibrary.simpleMessage(
      "세 단계로 연결(권장)",
    ),
    "tailscaleGuideSelfHostBody": MessageLookupByLibrary.simpleMessage(
      "무엇인가요: 연결이 항상 릴레이를 거치고 지연이 크면 자체 DERP 릴레이를, 공식 계정을 쓰고 싶지 않으면 자체 Headscale 제어 서버를 운영할 수 있습니다.\n기본값: 둘 다 필요 없습니다. 공식 릴레이와 서버가 바로 작동합니다.\n사용법: DERP는 공식 derper 문서대로 도메인과 인증서가 있는 서버에 배포한 뒤 관리 콘솔의 DERP map에 추가하세요. Headscale는 그 문서대로 배포한 뒤 여기서 제어 서버의 사용자 지정을 골라 https 주소를 입력하고 브라우저나 auth key로 로그인하세요.\n바뀌는 점: 자체 DERP는 릴레이 경로만 바꾸고 기기 신원은 바꾸지 않습니다. 제어 서버를 바꾸면 다른 기기 네트워크로 옮기는 것이어서 거기서 다시 로그인해야 하고 원래 네트워크의 기기는 보이지 않습니다.\n자주 묻는 문제: 직접 운영하거나 신뢰할 수 있는 서버만 사용하세요. 전체 기기 네트워크를 조정합니다. 백업에는 이 기기 키와 로그인 상태가 들어가지 않으며 로그아웃하면 지워집니다. 기기를 바꾸거나 재설치하면 다시 로그인해야 하고, 기기 이름이 같으면 주소는 보통 그대로입니다.",
    ),
    "tailscaleGuideSelfHostTitle": MessageLookupByLibrary.simpleMessage(
      "자체 DERP / Headscale",
    ),
    "tailscaleGuideStatusBody": MessageLookupByLibrary.simpleMessage(
      "무엇인가요: 이 기기가 지금 실제로 기기 네트워크에 있는지입니다.\n기본값: 설정할 것이 없습니다 — 몇 초마다 스스로 업데이트됩니다.\n사용법: 상태 행을 눌러 상세 페이지(계정, 트래픽, 이 기기, 출구 노드, 모든 피어)를 여세요. 브라우저에서 로그인한 뒤 돌아와 이 행을 보세요. 스스로 \'연결됨\'으로 바뀝니다.\n바뀌는 점: \'연결됨\'은 제어 평면에 실제로 도달했고 기기가 동기화됐다는 뜻입니다. \'연결 중\'은 아직 올라오는 중입니다. \'로그인 필요\'는 로그인이 없거나 거부됐다는 뜻입니다. \'승인 대기 중\'은 관리자가 관리 콘솔의 Machines에서 이 기기를 승인해야 한다는 뜻입니다.\n자주 묻는 문제: \'연결 중\'에 머물면 먼저 프록시 자체가 연결됐는지 확인한 뒤 이 페이지를 다시 여세요. 여기서는 연결됐다고 하지만 관리 콘솔에서 기기가 오프라인으로 보이면 콘솔을 믿고 상세 페이지에서 다시 로그인하세요.",
    ),
    "tailscaleGuideStatusTitle": MessageLookupByLibrary.simpleMessage(
      "상태: 그 의미",
    ),
    "tailscaleGuideTitle": MessageLookupByLibrary.simpleMessage(
      "Tailscale 가이드",
    ),
    "tailscaleGuideTroubleBody": MessageLookupByLibrary.simpleMessage(
      "로그인해도 아무 일도 없음: 새 로그인 링크를 받아 다시 여세요.\n승인 대기 중: Machines에서 이 기기를 승인하세요.\n시간 초과: 먼저 프록시 자체를 연결한 뒤 \'지금 확인\'을 누르세요.\n기기가 응답하지 않음: 온라인인지 확인하세요.\n스위치를 끄면 연결이 해제됩니다. 다음에는 로그인이 필요 없습니다.",
    ),
    "tailscaleGuideTroubleTitle": MessageLookupByLibrary.simpleMessage(
      "연결되지 않을 때",
    ),
    "tailscaleGuideUsesBody": MessageLookupByLibrary.simpleMessage(
      "먼저 두 가지를 구분하세요. 내 컴퓨터에 접속하는 데는 출구 노드가 필요 없습니다. 연결된 뒤 장치 이름이나 주소로 바로 접속하면 됩니다. 출구 노드 선택은 모든 인터넷 트래픽을 그 장치를 통해 내보내는 것입니다. 장치 이름과 주소는 상태 상세 페이지에서 해당 장치를 눌러 볼 수 있고, 이름이 안 열리면 주소를 시도하세요.\n1. 컴퓨터의 로컬 AI 모델 사용: 컴퓨터에서 Ollama, LM Studio 등을 실행하고 설정에서 다른 장치의 접속을 허용하세요(127.0.0.1만 수신하면 휴대폰이 닿지 못합니다). 방화벽 알림은 허용하세요. 휴대폰에서는 http://컴퓨터이름:11434(Ollama), OpenAI 호환 API는 http://컴퓨터이름:11434/v1 을 입력합니다. LM Studio는 보통 포트 1234이며 화면 표시를 따르세요. 모델은 컴퓨터에서 실행되고 휴대폰은 질문과 답변만 주고받으므로 클라우드로 데이터가 가지 않습니다.\n2. 파일: 컴퓨터에서 폴더를 공유하고(Windows: 폴더 우클릭 → 속성 → 공유, Mac: 시스템 설정 → 일반 → 공유 → 파일 공유), 휴대폰 파일 관리자에서 SMB/네트워크 저장소를 선택해 smb://컴퓨터이름/공유이름 과 컴퓨터 계정·비밀번호를 입력하세요. NAS도 장치 이름으로 같은 방식입니다.\n3. 원격 데스크톱: Windows Pro 설정에서 원격 데스크톱을 켜고, 휴대폰 원격 데스크톱 앱에 컴퓨터 이름을 입력해 컴퓨터 계정으로 로그인하세요. Mac은 화면 공유를 켜고 VNC 앱으로 연결합니다. 컴퓨터가 잠자지 않게 하세요.\n4. 홈 LAN 장치: 컴퓨터 뒤의 라우터, 프린터, 카메라, NAS는 컴퓨터가 서브넷 경로를 공유하게 한 뒤 여기서 \"서브넷 경로 수락\"을 켜고(단계는 해당 장 참조) 평소 LAN 주소로 접속하세요.\n5. 출구 노드는 가까운 장치 우선: 가깝고 안정적으로 온라인이며 가능하면 유선인 장치(옆의 컴퓨터 등)를 고르세요. 최종 출구 IP가 먼 서버와 같아도 첫 구간이 짧아 더 빠르고 부드럽습니다. 먼 서버는 백업으로 두세요. 일상 웹을 가장 빠르게 하려면 \"없음\"을 선택해 프록시 분배로 돌아가세요.\n6. 그 외: 개발 중인 웹사이트는 http://컴퓨터이름:포트 로 미리 보고, SSH, 홈 게임 서버, NAS 사진 백업도 주소를 장치 이름으로 바꾸면 됩니다.\n안전: 내 장치만 연결하고, 공유와 원격 데스크톱에는 강한 비밀번호를 쓰며, 쓰지 않는 공유는 끄세요. 이 서비스들을 라우터에서 공용 인터넷으로 포트 포워딩하지 마세요. Tailscale 접속으로 충분합니다.\n열리지 않으면 순서대로 확인: 두 장치 모두 온라인 → 서비스 실행 중이고 다른 장치 허용 → 방화벽 허용 → 포트 정확 → 이름 대신 주소 시도.",
    ),
    "tailscaleGuideUsesTitle": MessageLookupByLibrary.simpleMessage(
      "자주 쓰는 활용: 로컬 AI, 파일, 원격 데스크톱, 홈 LAN",
    ),
    "tailscaleGuideWhatBody": MessageLookupByLibrary.simpleMessage(
      "무엇인가요: Tailscale 앱을 설치하지 않아도 이 기기가 내 기기 네트워크에 참여해 집 컴퓨터와 다른 기기에 도달할 수 있습니다.\n기본값: 꺼짐. 꺼져 있는 동안 아무것도 전송되지 않습니다.\n사용법: 1. \'Tailscale에 연결\' 스위치를 켜세요. 2. 상태 행을 눌러 브라우저 로그인 링크를 열고 로그인하세요. 3. 돌아와 상태가 \'연결됨\'이 될 때까지 기다리세요.\n바뀌는 점: 끄면 이 기기가 연결 해제됩니다. 설정과 로그인은 유지되므로 다음에는 다시 로그인하지 않고 재연결됩니다. 연결 중에 설정을 바꾸면 Tailscale이 재연결되므로 먼저 확인을 묻습니다.\n자주 묻는 문제: 이 기기에서 이미 Tailscale 앱이 실행 중이면 둘 중 하나만 사용하세요. 자격 증명은 이 기기에만 암호화되어 보관되고 백업에 들어가지 않으며 로그에서는 가려집니다.",
    ),
    "tailscaleGuideWhatTitle": MessageLookupByLibrary.simpleMessage("무엇을 하나요"),
    "tailscaleHealthWarning": MessageLookupByLibrary.simpleMessage("상태 경고"),
    "tailscaleHostname": MessageLookupByLibrary.simpleMessage("기기 이름"),
    "tailscaleHostnameAuto": MessageLookupByLibrary.simpleMessage("자동"),
    "tailscaleHostnameDesc": m134,
    "tailscaleIdleHint": MessageLookupByLibrary.simpleMessage(
      "Tailscale은 켜져 있지만 프록시는 아직 실행되지 않았습니다. 프록시를 시작하면 이 페이지가 연결됩니다.",
    ),
    "tailscaleInvalidControlUrl": MessageLookupByLibrary.simpleMessage(
      "완전한 http(s) URL을 입력하거나, Tailscale용으로 비워 두세요.",
    ),
    "tailscaleInvalidHostname": MessageLookupByLibrary.simpleMessage(
      "기기 이름에는 문자, 숫자, 하이픈을 사용할 수 있으며 하이픈으로 시작하거나 끝날 수 없습니다.",
    ),
    "tailscaleKeyExpiryExpired": MessageLookupByLibrary.simpleMessage(
      "이 기기 키가 만료되었습니다. 다시 로그인하거나 관리 콘솔에서 키 만료를 끄세요.",
    ),
    "tailscaleKeyExpirySoon": m135,
    "tailscaleLastDialFailure": m136,
    "tailscaleLogin": MessageLookupByLibrary.simpleMessage("로그인"),
    "tailscaleLoginFailed": MessageLookupByLibrary.simpleMessage(
      "로그인 링크를 받을 수 없었습니다. 네트워크를 확인하고 다시 시도하거나 링크를 브라우저에 복사하세요.",
    ),
    "tailscaleLoginFrontPath": m137,
    "tailscaleLoginHint": MessageLookupByLibrary.simpleMessage(
      "브라우저에서 로그인을 마치면 이 페이지는 자동으로 연결됩니다. 인증 키는 필요 없습니다.",
    ),
    "tailscaleLoginKeyHint": MessageLookupByLibrary.simpleMessage(
      "저장된 Auth Key로 로그인 중입니다. 로그인이 필요한 상태가 계속되면 키가 만료되었거나 취소되었을 수 있습니다. 브라우저로 로그인하거나 새 키를 붙여넣으세요.",
    ),
    "tailscaleLoginLink": MessageLookupByLibrary.simpleMessage("브라우저 로그인 링크"),
    "tailscaleLoginLinkCopied": MessageLookupByLibrary.simpleMessage(
      "로그인 링크가 복사됐습니다",
    ),
    "tailscaleLoginLinkCopy": MessageLookupByLibrary.simpleMessage("로그인 링크 복사"),
    "tailscaleLoginLinkDesc": MessageLookupByLibrary.simpleMessage(
      "새로고침을 눌러 로그인 링크를 받은 뒤 열고 로그인하세요",
    ),
    "tailscaleLoginLinkExpiredHint": MessageLookupByLibrary.simpleMessage(
      "링크가 만료됐으면 \'새 링크 받기\'를 눌러 다른 링크를 받으세요.",
    ),
    "tailscaleLoginLinkGet": MessageLookupByLibrary.simpleMessage(
      "로그인 링크 받기 / 다시 받기",
    ),
    "tailscaleLoginLinkNotReady": MessageLookupByLibrary.simpleMessage(
      "아직 로그인 링크가 없습니다. 먼저 로그인을 눌러 링크를 기다린 뒤 복사하세요.",
    ),
    "tailscaleLoginLinkOpen": MessageLookupByLibrary.simpleMessage(
      "브라우저에서 열고 로그인",
    ),
    "tailscaleLoginLinkReady": MessageLookupByLibrary.simpleMessage(
      "로그인 링크가 준비되었습니다. 복사하거나 로그인을 눌러 여세요.",
    ),
    "tailscaleLoginNewLink": MessageLookupByLibrary.simpleMessage("새 링크 받기"),
    "tailscaleLogout": MessageLookupByLibrary.simpleMessage("로그아웃"),
    "tailscaleLogoutConfirm": MessageLookupByLibrary.simpleMessage(
      "이 기기는 tailnet을 떠나며, 다시 연결하려면 다시 로그인해야 합니다.",
    ),
    "tailscaleLogoutFailed": m138,
    "tailscaleLogoutKeyWarn": MessageLookupByLibrary.simpleMessage(
      "임시 기기가 아닌 상태에서 인증 키로 로그인했습니다: 로그아웃하면 그 키를 사용할 수 없게 됩니다.",
    ),
    "tailscaleMagicDnsSuffix": m139,
    "tailscaleOffHint": MessageLookupByLibrary.simpleMessage(
      "Tailscale이 꺼져 있습니다. 설정에서 켜면 tailnet에 참여할 수 있습니다.",
    ),
    "tailscaleOfflineCount": m140,
    "tailscaleOnlineCount": m141,
    "tailscalePeerAddresses": MessageLookupByLibrary.simpleMessage("주소"),
    "tailscalePeerDnsName": MessageLookupByLibrary.simpleMessage("도메인"),
    "tailscalePeerKeyExpiry": MessageLookupByLibrary.simpleMessage("키 만료"),
    "tailscalePeerLastSeen": MessageLookupByLibrary.simpleMessage("마지막 확인"),
    "tailscalePeerNotExit": MessageLookupByLibrary.simpleMessage("출구 노드가 아님"),
    "tailscalePeerOffline": MessageLookupByLibrary.simpleMessage("오프라인"),
    "tailscalePeerOnline": MessageLookupByLibrary.simpleMessage("온라인"),
    "tailscalePeerOs": MessageLookupByLibrary.simpleMessage("시스템"),
    "tailscalePeerPathDirect": MessageLookupByLibrary.simpleMessage("직접 연결"),
    "tailscalePeerPathPeerRelay": MessageLookupByLibrary.simpleMessage(
      "peer 릴레이 경유",
    ),
    "tailscalePeerPathRelay": MessageLookupByLibrary.simpleMessage(
      "DERP 릴레이 경유",
    ),
    "tailscalePeerPathUnknown": MessageLookupByLibrary.simpleMessage("경로 없음"),
    "tailscalePeerSubnetRoutes": MessageLookupByLibrary.simpleMessage("서브넷 경로"),
    "tailscalePhaseFailed": MessageLookupByLibrary.simpleMessage("연결 실패"),
    "tailscalePhaseIdle": MessageLookupByLibrary.simpleMessage("시작되지 않음"),
    "tailscalePhaseNeedsApproval": MessageLookupByLibrary.simpleMessage(
      "승인 대기 중",
    ),
    "tailscalePhaseNeedsLogin": MessageLookupByLibrary.simpleMessage("로그인 필요"),
    "tailscalePingDerp": m142,
    "tailscalePingDirect": m143,
    "tailscalePingFailed": MessageLookupByLibrary.simpleMessage("Ping 실패"),
    "tailscalePingPeerRelay": m144,
    "tailscalePinging": MessageLookupByLibrary.simpleMessage("Ping 중..."),
    "tailscaleReceived": MessageLookupByLibrary.simpleMessage("받음"),
    "tailscaleRelogin": MessageLookupByLibrary.simpleMessage("다시 로그인"),
    "tailscaleReloginConfirm": MessageLookupByLibrary.simpleMessage(
      "이 기기를 로그아웃하고 브라우저로 새로 로그인합니다. 저장된 로그인이 더 이상 작동하지 않을 때(예: 키 취소) 사용하세요.",
    ),
    "tailscaleSelfIp": m145,
    "tailscaleSent": MessageLookupByLibrary.simpleMessage("보냄"),
    "tailscaleStatus": MessageLookupByLibrary.simpleMessage("상태"),
    "tailscaleStatusCheck": MessageLookupByLibrary.simpleMessage("지금 확인"),
    "tailscaleStatusConnected": MessageLookupByLibrary.simpleMessage("연결됨"),
    "tailscaleStatusConnecting": MessageLookupByLibrary.simpleMessage(
      "연결 중...",
    ),
    "tailscaleStatusNeedsApproval": MessageLookupByLibrary.simpleMessage(
      "승인 대기 중: 관리자가 Tailscale 관리 콘솔에서 이 기기를 승인해야 합니다.",
    ),
    "tailscaleStatusNeedsLogin": MessageLookupByLibrary.simpleMessage(
      "로그인 필요: 아래 로그인 링크를 열어 로그인하세요. 이후 이 페이지는 자동으로 연결됩니다.",
    ),
    "tailscaleStatusNotRunning": MessageLookupByLibrary.simpleMessage(
      "아직 실행되지 않았습니다: 프록시를 시작한 뒤 다시 확인하세요.",
    ),
    "tailscaleStatusOff": MessageLookupByLibrary.simpleMessage("꺼짐"),
    "tailscaleStatusUnreachable": MessageLookupByLibrary.simpleMessage(
      "연결을 확인할 수 없었습니다(시간 초과). 네트워크와 인증 키를 확인한 뒤 다시 확인하세요.",
    ),
    "tailscaleSubnetRoutesCount": m146,
    "tailscaleTunOffNote": MessageLookupByLibrary.simpleMessage(
      "TUN이 꺼져 있습니다: TUN을 켜기 전까지 다른 앱에서 tailnet 주소에 도달하지 못할 수 있습니다.",
    ),
    "tailscaleUseBrowserLogin": MessageLookupByLibrary.simpleMessage(
      "브라우저 로그인 사용",
    ),
    "tcpConcurrent": MessageLookupByLibrary.simpleMessage("TCP 동시 연결"),
    "tcpConcurrentDesc": MessageLookupByLibrary.simpleMessage(
      "TCP 동시 다중 연결 허용",
    ),
    "testInterval": MessageLookupByLibrary.simpleMessage("테스트 간격"),
    "testIntervalDesc": MessageLookupByLibrary.simpleMessage(
      "자동 그룹이 노드를 다시 테스트하는 간격",
    ),
    "testTolerance": MessageLookupByLibrary.simpleMessage("지연 허용치"),
    "testToleranceDesc": MessageLookupByLibrary.simpleMessage(
      "다른 노드가 이만큼 빠를 때만 전환",
    ),
    "testUrl": MessageLookupByLibrary.simpleMessage("테스트 URL"),
    "testing": MessageLookupByLibrary.simpleMessage("검사 중"),
    "textScale": MessageLookupByLibrary.simpleMessage("텍스트 배율"),
    "textScaleDesc": MessageLookupByLibrary.simpleMessage(
      "앱 전체의 글자 크기를 조절합니다. 100%가 디자인 크기입니다.",
    ),
    "theme": MessageLookupByLibrary.simpleMessage("테마"),
    "themeColor": MessageLookupByLibrary.simpleMessage("테마 색상"),
    "themeDesc": MessageLookupByLibrary.simpleMessage("테마 색상 관련 설정"),
    "themeMode": MessageLookupByLibrary.simpleMessage("테마 모드"),
    "thisMonth": MessageLookupByLibrary.simpleMessage("이번 달"),
    "thisWeek": MessageLookupByLibrary.simpleMessage("이번 주"),
    "threeBounce": MessageLookupByLibrary.simpleMessage("트리플 바운스"),
    "threeColumns": MessageLookupByLibrary.simpleMessage("3열"),
    "threeInOut": MessageLookupByLibrary.simpleMessage("트리플 인아웃"),
    "tight": MessageLookupByLibrary.simpleMessage("조밀하게"),
    "time": MessageLookupByLibrary.simpleMessage("시간"),
    "timeoutLabel": MessageLookupByLibrary.simpleMessage("시간 초과"),
    "tip": MessageLookupByLibrary.simpleMessage("알림"),
    "titleTooLong": MessageLookupByLibrary.simpleMessage("제목이 너무 깁니다 (최대 20자)"),
    "tlsPortSniffer": MessageLookupByLibrary.simpleMessage("TLS 포트 스니핑"),
    "toastHideDetail": MessageLookupByLibrary.simpleMessage("원본 메시지 숨기기"),
    "toastViewDetail": MessageLookupByLibrary.simpleMessage("원본 메시지 보기"),
    "today": MessageLookupByLibrary.simpleMessage("오늘"),
    "todayTraffic": MessageLookupByLibrary.simpleMessage("오늘의 트래픽"),
    "toggle": MessageLookupByLibrary.simpleMessage("전환"),
    "tonalSpotScheme": MessageLookupByLibrary.simpleMessage("토널 스팟"),
    "tooManyRules": MessageLookupByLibrary.simpleMessage("규칙은 최대 5개까지 허용됩니다"),
    "toolAddRuleDesc": MessageLookupByLibrary.simpleMessage(
      "현재 프로필에 나만의 라우팅 규칙을 한 페이지에서 추가",
    ),
    "toolAddRuleDescShort": MessageLookupByLibrary.simpleMessage("라우팅 규칙 추가"),
    "toolHistoryClear": MessageLookupByLibrary.simpleMessage("기록 지우기"),
    "toolRuleMatchDesc": MessageLookupByLibrary.simpleMessage(
      "도메인이나 IP가 어떤 규칙에 걸리고 어떤 출구로 나가는지 확인",
    ),
    "toolRuleMatchDescShort": MessageLookupByLibrary.simpleMessage(
      "도메인의 규칙과 출구",
    ),
    "toolSpeedTestDesc": MessageLookupByLibrary.simpleMessage(
      "다운로드·업로드 속도와 지연 측정",
    ),
    "toolSpeedTestDescShort": MessageLookupByLibrary.simpleMessage(
      "다운로드·업로드·지연",
    ),
    "toolbox": MessageLookupByLibrary.simpleMessage("도구상자"),
    "toolboxDesc": MessageLookupByLibrary.simpleMessage("네트워크 진단·디버깅 및 유틸리티"),
    "toolboxEditTip": MessageLookupByLibrary.simpleMessage(
      "카드 오른쪽 손잡이를 끌어 위치를 옮기세요",
    ),
    "toolboxEditTipDesktop": MessageLookupByLibrary.simpleMessage(
      "손잡이를 끌어 위치를 옮기세요",
    ),
    "toolboxEditTipTv": MessageLookupByLibrary.simpleMessage("끌어서 위치를 옮기세요"),
    "tools": MessageLookupByLibrary.simpleMessage("도구"),
    "toolsSectionApp": MessageLookupByLibrary.simpleMessage("앱"),
    "toolsSectionAppearance": MessageLookupByLibrary.simpleMessage("외관"),
    "toolsSectionDataPrivacy": MessageLookupByLibrary.simpleMessage(
      "데이터 및 개인정보",
    ),
    "toolsSectionMesh": MessageLookupByLibrary.simpleMessage("메시 네트워킹"),
    "totalTraffic": MessageLookupByLibrary.simpleMessage("전체 전송량"),
    "tproxyGuideNotes": MessageLookupByLibrary.simpleMessage(
      "TPROXY와 VPN 모드는 절대 동시에 실행되지 않습니다. 모드 전환은 항상 완전한 중지를 거칩니다. 프록시를 중지하면 이 모드가 추가한 모든 ANGELA 체인, 규칙, 경로가 제거됩니다. 아무것도 남지 않습니다. LAN 및 사설 주소는 절대 캡처되지 않습니다.",
    ),
    "tproxyGuidePrereq": MessageLookupByLibrary.simpleMessage(
      "이 앱에 슈퍼유저 권한을 부여한 루팅된 기기(Magisk, KernelSU 또는 APatch)와 커널에 iptables TPROXY 타깃이 있어야 합니다(대부분의 최신 커널에 있습니다). 추가 모듈은 필요 없습니다.",
    ),
    "tproxyGuideScenes": MessageLookupByLibrary.simpleMessage(
      "다른 앱이 이미 VPN 슬롯을 차지하고 있거나, 테더링으로 프록시를 공유할 때 TPROXY를 선택하세요. TUN 기기 없이 이 기기와 전달(핫스팟) 트래픽을 모두 캡처합니다.",
    ),
    "tproxyGuideSteps": MessageLookupByLibrary.simpleMessage(
      "1. 설정을 열고 실행 모드를 TPROXY (Root)로 설정합니다.\n2. 돌아가서 평소처럼 프록시를 시작하고, 슈퍼유저 승인 창이 뜨면 허용합니다.\n3. 다른 모드로 바꾸려면 먼저 프록시를 중지한 뒤 다른 모드를 선택하고 다시 시작합니다.",
    ),
    "tproxyGuideTroubles": MessageLookupByLibrary.simpleMessage(
      "루트 오류로 시작 실패: 슈퍼유저 권한이 없거나 거부되었습니다. 루트 관리자에서 다시 부여하세요.\n연결됐지만 트래픽이 없음: 일부 커널이나 다른 방화벽 앱이 mangle 테이블을 다시 씁니다. 다른 프록시/방화벽 도구를 중지하고 다시 시도하세요.\n일부 앱은 투명 경로를 감지하고 연결을 거부합니다: 규칙에서 해당 앱을 제외하거나 대신 TUN (Root)을 사용하세요.",
    ),
    "tproxyPort": MessageLookupByLibrary.simpleMessage("Tproxy 포트"),
    "trafficRanking": MessageLookupByLibrary.simpleMessage("순위"),
    "trafficStatsClearTip": MessageLookupByLibrary.simpleMessage(
      "모든 트래픽 통계를 삭제할까요?",
    ),
    "trafficStatsDesc": MessageLookupByLibrary.simpleMessage(
      "일, 주, 월 단위로 트래픽이 어떤 사이트, 앱, 노드로 갔는지 봅니다",
    ),
    "trafficStatsDescShort": MessageLookupByLibrary.simpleMessage(
      "일·주·월별 트래픽 사용처",
    ),
    "trafficStatsDetail": MessageLookupByLibrary.simpleMessage("상세 기록"),
    "trafficStatsDetailDesc": MessageLookupByLibrary.simpleMessage(
      "도메인·프로세스·노드·규칙별로 기록합니다. 끄면 총량만 기록합니다",
    ),
    "trafficStatsDisabledTip": MessageLookupByLibrary.simpleMessage(
      "기본값은 꺼짐입니다. 꺼진 동안은 합계만 기록하고, 켜면 사이트·앱·노드별 상세를 기록합니다. 데이터는 이 기기에만 저장됩니다",
    ),
    "trafficStatsEnable": MessageLookupByLibrary.simpleMessage("트래픽 통계 사용"),
    "trafficStatsEnableDesc": MessageLookupByLibrary.simpleMessage(
      "켜면 트래픽이 어떤 사이트, 앱, 노드로 갔는지 기록합니다. 끄면 합계만 남습니다",
    ),
    "trafficStatsRetention": MessageLookupByLibrary.simpleMessage("데이터 보관 기간"),
    "trafficStatsSiteIcon": MessageLookupByLibrary.simpleMessage("사이트 아이콘 표시"),
    "trafficStatsSiteIconDesc": MessageLookupByLibrary.simpleMessage(
      "각 사이트 자체에서 아이콘을 가져와 로컬에 저장합니다",
    ),
    "trafficTrend": MessageLookupByLibrary.simpleMessage("추이"),
    "trafficUsage": MessageLookupByLibrary.simpleMessage("트래픽 사용량"),
    "trayClickBehavior": MessageLookupByLibrary.simpleMessage("트레이 클릭 동작"),
    "trayEnhancement": MessageLookupByLibrary.simpleMessage("트레이 기능 향상"),
    "trayEnhancementDesc": MessageLookupByLibrary.simpleMessage(
      "트레이 메뉴에서 프록시 그룹 제어",
    ),
    "trayIconInvert": MessageLookupByLibrary.simpleMessage("트레이 아이콘 반전"),
    "trayIconInvertDesc": MessageLookupByLibrary.simpleMessage(
      "현재 트레이 아이콘 색상 반전 설정",
    ),
    "tryManualRefresh": MessageLookupByLibrary.simpleMessage(
      "수동 새로고침을 시도해 보세요",
    ),
    "tun": MessageLookupByLibrary.simpleMessage("가상 어댑터 (TUN)"),
    "tun2socksGuideNotes": MessageLookupByLibrary.simpleMessage(
      "캡처에는 코어 SOCKS5 포트만 사용되며, 코어의 나머지 구성은 변하지 않습니다. 프록시를 중지하면 도우미가 중지되고 그 TUN 기기가 제거됩니다. 이 모드와 VPN 모드는 절대 함께 실행되지 않습니다.",
    ),
    "tun2socksGuidePrereq": MessageLookupByLibrary.simpleMessage(
      "이 앱에 슈퍼유저 권한을 부여한 루팅된 기기. 함께 제공되는 hev-socks5-tunnel 도우미(MIT 라이선스)가 TUN 기기를 만듭니다. 따로 설치할 것은 없습니다.",
    ),
    "tun2socksGuideScenes": MessageLookupByLibrary.simpleMessage(
      "호환성을 위한 대안입니다. TUN 기기는 hev-socks5-tunnel이 제공하고 트래픽은 그 SOCKS5 포트로 코어에 들어갑니다. 사용 중인 커널에서 TUN (Root)이 이상하게 동작하거나, 캡처를 코어와 분리하고 싶을 때 선택하세요.",
    ),
    "tun2socksGuideSteps": MessageLookupByLibrary.simpleMessage(
      "1. 설정을 열고 실행 모드를 TUN2SOCKS (Root)로 설정합니다.\n2. 돌아가서 평소처럼 프록시를 시작하고, 슈퍼유저 승인 창이 뜨면 허용합니다.\n3. 다른 모드로 바꾸려면 먼저 프록시를 중지한 뒤 다른 모드를 선택하고 다시 시작합니다.",
    ),
    "tun2socksGuideTroubles": MessageLookupByLibrary.simpleMessage(
      "도우미가 시작 시 종료됨: 앱 로그에서 hev-socks5-tunnel 메시지를 확인하세요. 대개 비정상 종료된 실행에서 남은 오래된 TUN 기기가 원인입니다. 와치독이 제거하니 다시 시작하세요.\nUDP가 많은 앱(게임, 통화)이 느리게 느껴짐: 이 경로는 홉이 하나 더 있습니다. TUN (Root)이나 TPROXY가 더 간결합니다.\n루트 오류로 시작 실패: 슈퍼유저 권한을 다시 부여하세요.",
    ),
    "tunDesc": MessageLookupByLibrary.simpleMessage("시스템 프록시와 함께 켜는 것이 기본"),
    "tunEnableRequireAdmin": MessageLookupByLibrary.simpleMessage(
      "TUN 가상 어댑터 기능을 사용하려면 관리자(ROOT) 권한이 필요합니다",
    ),
    "tunRootGuideNotes": MessageLookupByLibrary.simpleMessage(
      "TUN (Root)과 VPN 모드는 절대 동시에 실행되지 않습니다. 코어가 루트로 실행되므로 Android VPN 아이콘과 앱별 VPN 제어는 적용되지 않습니다. 프록시를 중지하면 코어가 자체 기기와 경로를 철거합니다. 비정상 종료 후 남은 것은 와치독이 정리합니다.",
    ),
    "tunRootGuidePrereq": MessageLookupByLibrary.simpleMessage(
      "이 앱에 슈퍼유저 권한을 부여한 루팅된 기기. 코어가 자체 TUN 기기를 직접 만들므로 VPN 권한 대화상자는 관여하지 않습니다.",
    ),
    "tunRootGuideScenes": MessageLookupByLibrary.simpleMessage(
      "VPN 모드에 가장 가까운 루트 형태입니다. 코어가 경로를 직접 관리하는 전체 기기 캡처(auto-route와 auto-redirect)입니다. VPN 모드가 다른 VPN 앱과 충돌하거나, Android가 아닌 코어가 라우팅을 맡기를 원할 때 선택하세요.",
    ),
    "tunRootGuideSteps": MessageLookupByLibrary.simpleMessage(
      "1. 설정을 열고 실행 모드를 TUN (Root)으로 설정합니다.\n2. 돌아가서 평소처럼 프록시를 시작하고, 슈퍼유저 승인 창이 뜨면 허용합니다.\n3. 다른 모드로 바꾸려면 먼저 프록시를 중지한 뒤 다른 모드를 선택하고 다시 시작합니다.",
    ),
    "tunRootGuideTroubles": MessageLookupByLibrary.simpleMessage(
      "루트 오류로 시작 실패: 루트 관리자에서 슈퍼유저 권한을 다시 부여하세요.\n일부 트래픽이 프록시를 우회함: 충돌하는 경로를 가진 다른 도구가 없는지 확인하세요. TUN 설정의 strict-route로 조일 수 있습니다.\nIPv6 유출: 설정에서 IPv6를 활성화하거나 TUN 설정에서 IPv6 경로를 제외하세요.",
    ),
    "tunStackGvisorDesc": MessageLookupByLibrary.simpleMessage(
      "gVisor 사용자 공간 스택: 기능이 풍부하고 격리가 잘 됩니다.",
    ),
    "tunStackMipsDesc": MessageLookupByLibrary.simpleMessage(
      "오버헤드가 낮은 가벼운 사용자 공간 스택. 기본값입니다.",
    ),
    "tunStackMixedDesc": MessageLookupByLibrary.simpleMessage(
      "TCP는 시스템 스택으로, UDP는 gVisor로.",
    ),
    "tunStackSystemDesc": MessageLookupByLibrary.simpleMessage(
      "운영체제에 내장된 네트워크 스택을 사용합니다.",
    ),
    "tunStartFailed": MessageLookupByLibrary.simpleMessage(
      "TUN 시작에 실패했습니다: 가상 어댑터를 만들 수 없어 현재 트래픽이 TUN 프록시로 보호되지 않습니다. 관리자 권한과 TUN 설정을 확인한 뒤 다시 시도하세요. 아래 원본 메시지를 펼쳐 보거나 복사할 수 있습니다.",
    ),
    "tunVirtualAddress": MessageLookupByLibrary.simpleMessage(
      "TUN 가상 네트워크 어댑터",
    ),
    "tunnel": MessageLookupByLibrary.simpleMessage("터널"),
    "tunnelAddress": MessageLookupByLibrary.simpleMessage("바인딩 주소"),
    "tunnelAddressHint": MessageLookupByLibrary.simpleMessage(
      "예: 127.0.0.1:6553",
    ),
    "tunnelDesc": MessageLookupByLibrary.simpleMessage("포트 포워딩 터널 사용"),
    "tunnelList": MessageLookupByLibrary.simpleMessage("포워딩 목록"),
    "tunnelNetwork": MessageLookupByLibrary.simpleMessage("네트워크 프로토콜"),
    "tunnelNetworkHint": MessageLookupByLibrary.simpleMessage("예: tcp, udp"),
    "tunnelProxy": MessageLookupByLibrary.simpleMessage("프록시 이름"),
    "tunnelProxyHint": MessageLookupByLibrary.simpleMessage("예: proxy (선택사항)"),
    "tunnelTarget": MessageLookupByLibrary.simpleMessage("목적지 주소"),
    "tunnelTargetHint": MessageLookupByLibrary.simpleMessage(
      "예: 114.114.114.114:53",
    ),
    "tvScanImport": MessageLookupByLibrary.simpleMessage("스캔 / LAN 가져오기"),
    "tvScanImportDesc": MessageLookupByLibrary.simpleMessage(
      "스마트폰으로 스캔하거나 LAN을 통해 TV로 프로필 푸시",
    ),
    "tvScanManualUrl": MessageLookupByLibrary.simpleMessage(
      "스마트폰 브라우저에 직접 입력할 수도 있습니다:",
    ),
    "tvScanNoNetwork": MessageLookupByLibrary.simpleMessage(
      "사용 가능한 LAN을 찾을 수 없습니다. Wi-Fi를 확인하세요",
    ),
    "tvScanStep1": MessageLookupByLibrary.simpleMessage(
      "스마트폰과 TV가 동일한 Wi-Fi 네트워크에 연결되어 있는지 확인",
    ),
    "tvScanStep2": MessageLookupByLibrary.simpleMessage(
      "지원되는 카메라 또는 브라우저로 QR 코드를 스캔하세요",
    ),
    "tvScanStep3": MessageLookupByLibrary.simpleMessage(
      "웹페이지에서 구독 링크를 붙여넣거나 프로필을 업로드하여 푸시하세요",
    ),
    "tvScanSuccess": MessageLookupByLibrary.simpleMessage(
      "프로필이 푸시되었습니다. 가져오는 중...",
    ),
    "tvScanWaiting": MessageLookupByLibrary.simpleMessage(
      "스마트폰에서 프로필 푸시 대기 중...",
    ),
    "twoColumns": MessageLookupByLibrary.simpleMessage("2열"),
    "unableToUpdateCurrentProfileDesc": MessageLookupByLibrary.simpleMessage(
      "현재 프로필을 업데이트할 수 없습니다. 네트워크와 구독 링크가 만료되지 않았는지 확인한 뒤 다시 업데이트하세요.",
    ),
    "unauthorized": MessageLookupByLibrary.simpleMessage("인증 안 됨"),
    "undo": MessageLookupByLibrary.simpleMessage("실행 취소"),
    "unifiedDelay": MessageLookupByLibrary.simpleMessage("통합 지연 시간"),
    "unifiedDelayDesc": MessageLookupByLibrary.simpleMessage(
      "핸드셰이크 등 추가 지연 시간 제외",
    ),
    "unknown": MessageLookupByLibrary.simpleMessage("알 수 없음"),
    "unlockProxy": MessageLookupByLibrary.simpleMessage("고정 해제"),
    "unlocked": MessageLookupByLibrary.simpleMessage("완료됨"),
    "unnamed": MessageLookupByLibrary.simpleMessage("제목 없음"),
    "unpin": MessageLookupByLibrary.simpleMessage("고정 해제"),
    "update": MessageLookupByLibrary.simpleMessage("업데이트"),
    "updateDownloadFailedReason": m147,
    "updateDownloading": MessageLookupByLibrary.simpleMessage("업데이트 다운로드 중"),
    "updateInstallLaunchFailed": m148,
    "updatePartialSummary": m149,
    "updatePartialSummaryDetailed": m150,
    "updatePaused": MessageLookupByLibrary.simpleMessage("일시 정지됨"),
    "updateTime": MessageLookupByLibrary.simpleMessage("업데이트 시간"),
    "updateUnverifiedDownloadAnyway": MessageLookupByLibrary.simpleMessage(
      "브라우저로 다운로드",
    ),
    "updateUnverifiedDownloadTitle": MessageLookupByLibrary.simpleMessage(
      "검증할 수 없는 다운로드",
    ),
    "updateUnverifiedDownloadUnavailable": MessageLookupByLibrary.simpleMessage(
      "검증되지 않은 다운로드 경고를 표시할 수 없어, 경고 없이 검증되지 않은 파일을 다운로드하지 않도록 다운로드 페이지를 열지 않았습니다. 나중에 업데이트를 다시 확인하세요. 계속 실패하면 GitHub 릴리스 페이지에서 직접 패키지를 받아 설치 전에 출처를 확인하세요.",
    ),
    "updateUnverifiedDownloadWarning": MessageLookupByLibrary.simpleMessage(
      "앱이 이 릴리스를 검증할 수 없습니다. 앱 내 검증에 필요한 서명된 체크섬 매니페스트나 패키지 다이제스트가 없어 앱 내 업데이트처럼 파일 무결성을 확인할 수 없습니다. 브라우저로 다운로드하면 파일의 신뢰성은 GitHub 웹사이트와 TLS 연결에만 의존하며, 다운로드한 파일이 변조되지 않았음을 앱이 보장할 수 없습니다. 현재 네트워크나 출처를 완전히 신뢰할 수 없으면 취소하고 나중에 업데이트를 다시 확인하세요. 계속하면 브라우저 다운로드 페이지가 열립니다. 설치 전에 직접 출처를 확인하세요.",
    ),
    "updateVerifyFailed": MessageLookupByLibrary.simpleMessage(
      "다운로드한 파일이 검증에 실패하여 삭제했습니다. 다시 다운로드하세요. 계속 실패하면 GitHub 릴리스 페이지에서 패키지를 받으세요.",
    ),
    "updateVerifying": MessageLookupByLibrary.simpleMessage("다운로드한 파일 검증 중"),
    "upload": MessageLookupByLibrary.simpleMessage("상향 속도"),
    "uploadSpeed": MessageLookupByLibrary.simpleMessage("업로드 속도"),
    "url": MessageLookupByLibrary.simpleMessage("URL"),
    "urlDesc": MessageLookupByLibrary.simpleMessage("URL 주소로 프로필 가져오기"),
    "urlTip": m151,
    "usageExpiryLabel": MessageLookupByLibrary.simpleMessage("만료"),
    "usageRemainingLabel": MessageLookupByLibrary.simpleMessage("잔여"),
    "usageStyle": MessageLookupByLibrary.simpleMessage("사용량 스타일"),
    "usageStyleBar": MessageLookupByLibrary.simpleMessage("막대"),
    "usageStyleBarDesc": MessageLookupByLibrary.simpleMessage(
      "구독 사용량을 진행 막대로 표시합니다.",
    ),
    "usageStyleConcentric": MessageLookupByLibrary.simpleMessage("동심원"),
    "usageStyleConcentricDesc": MessageLookupByLibrary.simpleMessage(
      "구독 사용량을 동심원 링으로 표시합니다.",
    ),
    "usageStyleRing": MessageLookupByLibrary.simpleMessage("링"),
    "usageStyleRingDesc": MessageLookupByLibrary.simpleMessage(
      "구독 사용량을 단일 링으로 표시합니다.",
    ),
    "usageTotalLabel": MessageLookupByLibrary.simpleMessage("총량"),
    "usageUsedLabel": MessageLookupByLibrary.simpleMessage("사용됨"),
    "useGlobalScriptOverride": MessageLookupByLibrary.simpleMessage(
      "프로필별 스크립트",
    ),
    "useHosts": MessageLookupByLibrary.simpleMessage("Hosts 사용"),
    "useHostsDesc": MessageLookupByLibrary.simpleMessage("hosts 파일을 먼저 확인"),
    "useSystemHosts": MessageLookupByLibrary.simpleMessage("시스템 Hosts 사용"),
    "useSystemHostsDesc": MessageLookupByLibrary.simpleMessage(
      "운영체제에 내장된 hosts 파일도 함께 적용합니다",
    ),
    "userAuth": MessageLookupByLibrary.simpleMessage("사용자 인증"),
    "userAuthEmpty": MessageLookupByLibrary.simpleMessage(
      "인증 사용자가 설정되지 않았습니다. LAN 연결에는 자격 증명이 필요하지 않습니다",
    ),
    "username": MessageLookupByLibrary.simpleMessage("사용자 이름"),
    "usernameCannotContainColon": MessageLookupByLibrary.simpleMessage(
      "사용자 이름에는 콜론(:)을 포함할 수 없습니다",
    ),
    "value": MessageLookupByLibrary.simpleMessage("값"),
    "vibrantScheme": MessageLookupByLibrary.simpleMessage("바이브런트"),
    "view": MessageLookupByLibrary.simpleMessage("보기"),
    "viewDetailedIpData": MessageLookupByLibrary.simpleMessage("상세 IP 데이터 보기"),
    "vpn": MessageLookupByLibrary.simpleMessage("VPN"),
    "vpnDesc": MessageLookupByLibrary.simpleMessage("VPN 관련 설정 변경"),
    "vpnEnableDesc": MessageLookupByLibrary.simpleMessage(
      "VpnService로 시스템 트래픽 라우팅",
    ),
    "vpnStartFailed": MessageLookupByLibrary.simpleMessage(
      "VPN 시작에 실패했습니다. 잠시 후 다시 시도하세요. 반복되면 앱을 다시 시작하세요.",
    ),
    "vpnSystemProxyDesc": MessageLookupByLibrary.simpleMessage(
      "VPN과 함께 켜는 것이 기본",
    ),
    "vpnSystemProxyGuideBody": MessageLookupByLibrary.simpleMessage(
      "휴대폰에서는 VPN과 시스템 프록시를 함께 켜는 것이 정상적인 기본값이며, 둘 중 하나를 고르는 것이 아닙니다.\n\nVPN은 앱 트래픽을 코어로 라우팅합니다. 시스템 프록시는 VPN에 HTTP 프록시(이 기기의 혼합 포트)를 추가로 붙여, 시스템 HTTP 프록시를 읽는 앱이 이를 통해 코어에 요청을 넘기게 합니다. 무시하는 앱은 여전히 VPN을 거칩니다. 끄더라도 VPN이 꺼지지 않으며 트래픽은 VPN과 규칙을 따릅니다.\n\nAndroid 10 이상에서만 됩니다. VPN을 끄고 시스템 프록시만 켜면 경로 없는 VPN 서비스가 프록시 주소만 알리고 트래픽은 가로채지 않습니다(VPN 아이콘은 표시됩니다). 프록시를 따르는 앱은 코어를 쓰고 나머지는 직접 연결됩니다. 실행 중 변경은 재시작해야 적용됩니다.",
    ),
    "vpnSystemProxyGuideTitle": MessageLookupByLibrary.simpleMessage(
      "Android의 시스템 프록시",
    ),
    "vpnTip": MessageLookupByLibrary.simpleMessage("VPN 재시작 후 적용됩니다"),
    "wakelock": MessageLookupByLibrary.simpleMessage("화면 켜짐 고정"),
    "wakelockDescription": MessageLookupByLibrary.simpleMessage(
      "화면 자동 꺼짐을 방지하는 스크린 웨이크록을 활성화합니다. 백그라운드 작업을 유지할 때 유용합니다.",
    ),
    "wakelockToggleFailed": MessageLookupByLibrary.simpleMessage(
      "웨이크락 전환에 실패했습니다. 상태는 변경되지 않았습니다",
    ),
    "wanderingCubes": MessageLookupByLibrary.simpleMessage("원더링 큐브"),
    "wave": MessageLookupByLibrary.simpleMessage("웨이브"),
    "waveSpinner": MessageLookupByLibrary.simpleMessage("웨이브 스피너"),
    "weakNetwork": MessageLookupByLibrary.simpleMessage("약한 네트워크 적응"),
    "weakNetworkDesc": MessageLookupByLibrary.simpleMessage(
      "약한 신호와 핸드오버 시 자동 조정해 끊김을 막고 수 초 내 복구",
    ),
    "weakNetworkTierNormal": MessageLookupByLibrary.simpleMessage(
      "현재: 정상 네트워크",
    ),
    "weakNetworkTierWeak": MessageLookupByLibrary.simpleMessage(
      "현재: 신호 약함/전환 중 — 스트림이 끊기지 않도록 조정됨",
    ),
    "weakNetworkUdpRestricted": MessageLookupByLibrary.simpleMessage(
      "이 네트워크는 UDP가 제한된 것으로 보입니다: 자동 그룹에서 UDP 노드 우선순위를 낮췄습니다. TCP 유형 노드가 더 안정적입니다",
    ),
    "webDAVConfiguration": MessageLookupByLibrary.simpleMessage("WebDAV 설정"),
    "whitelist": MessageLookupByLibrary.simpleMessage("화이트리스트"),
    "whitelistMode": MessageLookupByLibrary.simpleMessage("화이트리스트 모드"),
    "windowMaximize": MessageLookupByLibrary.simpleMessage("창 최대화"),
    "windowMinimize": MessageLookupByLibrary.simpleMessage("창 최소화"),
    "windowPin": MessageLookupByLibrary.simpleMessage("창 항상 위"),
    "windowRestore": MessageLookupByLibrary.simpleMessage("창 복원"),
    "writeToSystem": MessageLookupByLibrary.simpleMessage("시스템 적용"),
    "writeToSystemDesc": MessageLookupByLibrary.simpleMessage("관리자 권한이 필요합니다"),
    "xattrUnsupportedFallback": MessageLookupByLibrary.simpleMessage(
      "파일 시스템이 파일 capability(xattr)를 지원하지 않아 setuid로 대체했습니다",
    ),
    "years": m152,
    "zygiskEnhance": MessageLookupByLibrary.simpleMessage("Zygisk DNS 강화"),
    "zygiskEnhanceDesc": MessageLookupByLibrary.simpleMessage(
      "시스템 DNS를 앱별로 나누고 리졸버 캐시를 분리합니다. 루트와 강화 모듈이 설치된 Zygisk Next(또는 Magisk 내장 Zygisk)가 필요합니다.",
    ),
    "zygiskGuideNotes": MessageLookupByLibrary.simpleMessage(
      "강화는 앱 밖에 있습니다(Zygisk 모듈). 이 앱을 삭제해도 강화는 제거되지 않고, 강화를 제거해도 앱에 영향이 없습니다. 토글 변경은 다음 프록시 시작 때 적용됩니다.",
    ),
    "zygiskGuidePrereq": MessageLookupByLibrary.simpleMessage(
      "루팅된 기기, Zygisk Next 설치(또는 Magisk에서 Zygisk 활성화), AsteriskEnhance 방식 모듈 설치 및 활성화, 그 뒤 재부팅. 이 앱이 구성을 감지합니다. 모듈 자체는 루트 관리자에서 설치합니다.",
    ),
    "zygiskGuideScenes": MessageLookupByLibrary.simpleMessage(
      "시스템 DNS가 유출되거나 앱이 프록시 DNS를 우회할 때 사용하세요. 강화는 시스템 리졸버를 앱별로 나누고 각 앱의 리졸버 캐시를 따로 유지하므로, 이름 해석이 트래픽과 같은 분기를 따릅니다.",
    ),
    "zygiskGuideSteps": MessageLookupByLibrary.simpleMessage(
      "1. 루트 관리자에서 Zygisk Next와 강화 모듈을 설치하고 둘 다 활성화한 뒤 재부팅합니다.\n2. 여기로 돌아와 설정에서 Zygisk DNS 강화를 켭니다. 상태 줄에 Zygisk가 감지되었다고 표시되어야 합니다.\n3. 루트 실행 모드(TPROXY, TUN2SOCKS 또는 BPF2SOCKS)를 선택하고 프록시를 시작합니다.",
    ),
    "zygiskGuideTroubles": MessageLookupByLibrary.simpleMessage(
      "상태에 감지되지 않았다고 표시됨: 모듈이 설치/활성화되지 않았거나 설치 후 재부팅하지 않았습니다. 재부팅한 뒤 다시 확인하세요.\n강화를 켰는데 DNS가 변하지 않음: 3단계에 나열된 루트 모드에만 적용됩니다. VPN 모드와 TUN (Root)은 DNS를 직접 관리합니다.\n켜면 어떤 앱이 네트워크를 잃음: 모듈의 앱 목록에서 해당 앱에 대해 강화를 끄거나 강화 전체를 비활성화하세요.",
    ),
    "zygiskStatusMissing": MessageLookupByLibrary.simpleMessage(
      "Zygisk가 감지되지 않음",
    ),
    "zygiskStatusOk": MessageLookupByLibrary.simpleMessage("Zygisk 감지됨"),
  };
}
