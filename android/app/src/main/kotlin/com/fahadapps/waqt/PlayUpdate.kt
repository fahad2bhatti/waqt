package com.fahadapps.waqt

import android.app.Activity
import android.content.Context
import com.google.android.play.core.appupdate.AppUpdateManagerFactory
import com.google.android.play.core.appupdate.AppUpdateOptions
import com.google.android.play.core.install.model.AppUpdateType
import com.google.android.play.core.install.model.InstallStatus
import com.google.android.play.core.install.model.UpdateAvailability

/** Google Play's own "Update available" dialog; the download runs while the app is used. */
object PlayUpdate {
    private val underWay = setOf(
        InstallStatus.PENDING,
        InstallStatus.DOWNLOADING,
        InstallStatus.DOWNLOADED,
        InstallStatus.INSTALLING,
    )

    /** Answers true when the dialog was shown. */
    fun ask(activity: Activity, done: (Boolean) -> Unit) {
        val manager = AppUpdateManagerFactory.create(activity)
        manager.appUpdateInfo
            .addOnSuccessListener { info ->
                val show = info.updateAvailability() == UpdateAvailability.UPDATE_AVAILABLE &&
                    info.installStatus() !in underWay &&
                    info.isUpdateTypeAllowed(AppUpdateType.FLEXIBLE) &&
                    !AzanService.isActive() &&
                    !activity.isFinishing
                if (show) {
                    manager.startUpdateFlow(
                        info,
                        activity,
                        AppUpdateOptions.defaultOptions(AppUpdateType.FLEXIBLE),
                    )
                }
                done(show)
            }
            // Offline, or not installed from Play.
            .addOnFailureListener { done(false) }
    }

    /** Installs a finished download. This closes the app, so only while it is [hidden]. */
    fun installDownloaded(context: Context, hidden: () -> Boolean) {
        val manager = AppUpdateManagerFactory.create(context)
        manager.appUpdateInfo.addOnSuccessListener { info ->
            if (info.installStatus() == InstallStatus.DOWNLOADED && hidden() && !AzanService.isActive()) {
                manager.completeUpdate()
            }
        }
    }
}
