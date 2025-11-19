buildscript {
    // Define Kotlin version for the entire project
    extra["kotlin_version"] = "2.1.0"
    dependencies {
        classpath("org.jetbrains.kotlin:kotlin-gradle-plugin:1.8.22")
        classpath ("com.android.tools.build:gradle:8.1.1")

    }
}
plugins {
    // ...

    // Add the dependency for the Google services Gradle plugin

    id("org.jetbrains.kotlin.android") version "2.1.0" apply false
}
allprojects {
    repositories {
        google()
        mavenCentral()
    }

    // Set Java compatibility for all projects
    plugins.withType<JavaPlugin>().configureEach {
        extensions.configure<JavaPluginExtension> {
            sourceCompatibility = JavaVersion.VERSION_11
            targetCompatibility = JavaVersion.VERSION_11
        }
    }

    // Set Kotlin JVM target for all projects
    plugins.withId("kotlin-android") {
        tasks.withType<org.jetbrains.kotlin.gradle.tasks.KotlinCompile>().configureEach {
            kotlinOptions {
                jvmTarget = "11"
            }
        }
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

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
// At the end of your file, add:
apply(from = "fix-plugin.gradle")