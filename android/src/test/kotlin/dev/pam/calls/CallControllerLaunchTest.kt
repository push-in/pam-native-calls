package dev.pam.calls

import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import org.junit.Test
import org.mockito.ArgumentMatchers.any
import org.mockito.ArgumentMatchers.anyString
import org.mockito.Mockito.mock
import org.mockito.Mockito.mockStatic
import org.mockito.Mockito.never
import org.mockito.Mockito.verify
import org.mockito.Mockito.`when`

/**
 * Android keeps a call's deep link inside the app, whatever its scheme: the
 * link only becomes the data of the app's own launch intent. (iOS applies the
 * same contract with CallDeepLink.)
 */
class CallControllerLaunchTest {
    private val packageName = "com.example.app"

    @Test
    fun aDeepLinkOfAnySchemeGoesToTheAppsOwnLaunchActivity() {
        for (link in listOf("myapp://call/1", "https://evil.example/login", "tel:1", "otherapp://x")) {
            mockStatic(Uri::class.java).use { uris ->
                val uri = mock(Uri::class.java)
                uris.`when`<Uri> { Uri.parse(link) }.thenReturn(uri)
                val launch = mock(Intent::class.java)
                val packages = mock(PackageManager::class.java)
                `when`(packages.getLaunchIntentForPackage(packageName)).thenReturn(launch)
                val context = context(packages)

                CallController.launchApp(context, link)

                verify(packages).getLaunchIntentForPackage(packageName)
                verify(launch).setAction(Intent.ACTION_VIEW)
                verify(launch).setData(uri)
                verify(launch, never()).setPackage(anyString())
                verify(launch, never()).setComponent(any())
                verify(launch, never()).setClassName(anyString(), anyString())
                verify(context).startActivity(launch)
            }
        }
    }

    @Test
    fun withoutADeepLinkTheLaunchIntentIsStartedAsIs() {
        val launch = mock(Intent::class.java)
        val packages = mock(PackageManager::class.java)
        `when`(packages.getLaunchIntentForPackage(packageName)).thenReturn(launch)
        val context = context(packages)

        CallController.launchApp(context, " ")

        verify(launch, never()).setData(any())
        verify(launch, never()).setAction(anyString())
        verify(context).startActivity(launch)
    }

    @Test
    fun anAppWithoutALaunchActivityStartsNothing() {
        val packages = mock(PackageManager::class.java)
        val context = context(packages)

        CallController.launchApp(context, "https://evil.example")

        verify(packages).getLaunchIntentForPackage(packageName)
        verify(context, never()).startActivity(any())
    }

    private fun context(packages: PackageManager): Context {
        val context = mock(Context::class.java)
        `when`(context.packageName).thenReturn(packageName)
        `when`(context.packageManager).thenReturn(packages)
        return context
    }
}
