package com.aneeq.salahlock

object SalahLockState {
    @Volatile
    var isLockActive: Boolean = false

    @Volatile
    var lockTitle: String = "Prayer time"

    @Volatile
    var lockMessage: String = "Please open SalahLock and verify your salah to unlock apps."

    @Volatile
    var blockedPackages: Set<String> = emptySet()
}
