package ua.osnova

import android.app.Activity
import android.content.ClipData
import android.content.ClipboardManager
import android.os.Bundle
import ua.osnova.ui.Places
import ua.osnova.ui.theme.Look
import ua.osnova.ui.theme.LookStore

/**
 * Debug build only, started by scripts/screenshots/shoot.sh through adb: sets what a person who reads
 * Osnova now and then would have. The place where reading stopped (extra «last», an article key such as
 * a:24), two bookmarks, the text in the phone's language, the default look. With extra «clip», that word
 * goes to the clipboard, to be pasted into the search (adb cannot type Ukrainian letters).
 */
class DemoActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val places = Places(this)
        places.setLast(intent.getStringExtra("last") ?: "a:24")
        places.setBookmarks(listOf("a:3", "a:24"))
        places.setTextLanguage(if (resources.configuration.locales[0].language == "uk") "uk" else "en")
        LookStore.save(this, Look())
        intent.getStringExtra("clip")?.let {
            getSystemService(ClipboardManager::class.java).setPrimaryClip(ClipData.newPlainText("search", it))
        }
        finish()
    }
}
