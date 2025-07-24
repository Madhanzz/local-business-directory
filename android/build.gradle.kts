// ✅ Add this buildscript block at the top
buildscript {
    dependencies {
        classpath("com.google.gms:google-services:4.4.1") // Firebase plugin
    }
}

allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory = rootProject.layout.buildDirectory.dir("../../build").get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}

subprojects {
    project.evaluationDependsOn(":app")
}
plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")

    // ✅ Add this line
    
    id("com.google.gms.google-services") version "4.4.2" apply false
}


tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
