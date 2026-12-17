# JavaScript köprüsü (window.AndroidBridge) yansıma ile çağrılır; küçültme sırasında silinmesin.
-keepclassmembers class com.metropol.citybuilder.MainActivity$Bridge {
    @android.webkit.JavascriptInterface <methods>;
}
-keepattributes JavascriptInterface
