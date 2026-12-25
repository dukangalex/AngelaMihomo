package app.angelamihomo.models

import java.net.InetAddress

enum class AccessControlMode {
    acceptSelected, rejectSelected,
}

data class AccessControl(
    val enable: Boolean,
    val mode: AccessControlMode,
    val acceptList: List<String>,
    val rejectList: List<String>,
)

data class CIDR(val address: InetAddress, val prefixLength: Int)

data class VpnOptions(
    val enable: Boolean,
    val port: Int,
    val accessControl: AccessControl,
    val allowBypass: Boolean,
    val systemProxy: Boolean,
    val bypassDomain: List<String>,
    val routeAddress: List<String>,
    val includePackage: List<String> = emptyList(),
    val excludePackage: List<String> = emptyList(),
    val routeMode: String = "config",
    val ipv4Address: String,
    val ipv6Address: String,
    val dnsServerAddress: String,
    val dozeSuspend: Boolean = false,
    val mtu: Int = 9000,
) {
    /**
     * System-proxy-only run (2026-12-25): VPN/TUN off but the
     * system-proxy switch on. Android only hands apps a system
     * proxy through VpnService.setHttpProxy, so this mode still
     * establishes a VpnService — but with no routes, no DNS and
     * no package rules, so nothing is captured at the IP layer;
     * proxy-aware apps reach the mixed port, everything else
     * goes direct exactly as the desktop system-proxy-only
     * mode leaks. The TUN switch itself stays off.
     */
    val proxyOnly: Boolean get() = !enable && systemProxy
}

data class StartForegroundParams(
    val title: String,
    val content: String,
)