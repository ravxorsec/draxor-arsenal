
rule pranto_reverse_shell {
  meta:
    severity = "high"
    description = "reverse shell fragment"
  strings:
    $a = "/dev/tcp/"
    $b = "bash -i >&"
    $c = "nc -e /bin/"
    $d = "socat exec:"
    $e = "sh -i >&"
  condition:
    any of them
}

rule pranto_stager {
  meta:
    severity = "high"
    description = "encoded or piped download stager"
  strings:
    $a = /base64[ \t]+-d[^\n]{0,40}\|[ \t]*(ba)?sh/
    $b = /(curl|wget)[^\n|]{0,160}\|[ \t]*(ba)?sh/
    $c = "IEX (New-Object"
  condition:
    any of them
}

rule pranto_miner {
  meta:
    severity = "high"
    description = "cryptominer indicators"
  strings:
    $a = "stratum+tcp://"
    $b = "stratum+ssl://"
    $c = "xmrig"
    $d = "--donate-level"
  condition:
    2 of them
}

rule pranto_preload_hijack {
  meta:
    severity = "high"
    description = "LD_PRELOAD hijack"
  strings:
    $a = /LD_PRELOAD[ \t]*=[ \t]*\/(tmp|dev\/shm)\//
  condition:
    any of them
}

rule pranto_log_tamper {
  meta:
    severity = "medium"
    description = "log destruction command"
  strings:
    $a = "/var/log/wtmp"
    $b = "audit.log"
    $c = "shred -"
    $d = "history -c"
  condition:
    ($c or $d) and any of ($a, $b)
}
