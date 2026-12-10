// Test-only options of `pam-native plugin:harness` (application builds never read this file).
android {
    testOptions {
        // CallController's object initializer builds a main-thread Handler.
        unitTests.isReturnDefaultValues = true
    }
}

dependencies {
    testImplementation("org.mockito:mockito-core:5.25.0")
}
