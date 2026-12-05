# Keep Razorpay Checkout SDK classes and JS bridge in R8 release builds
-keepclassmembers class * {
    @android.webkit.JavascriptInterface <methods>;
}
-keepclassmembers class com.razorpay.** { *; }
-dontwarn com.razorpay.**
