buildscript {
    repositories {
        google()
        mavenCentral()
    }
    dependencies {
        // CORRECT KOTLIN DSL SYNTAX
        classpath("com.android.tools.build:gradle:8.2.0")
        classpath("org.jetbrains.kotlin:kotlin-gradle-plugin:1.9.10")
        classpath("com.google.gms:google-services:4.4.2")  // ← LATEST
    }
}

allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

// Custom build directory (optional — keep if you want)
val newBuildDir = rootProject.layout.buildDirectory.dir("../../build").get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}

subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}