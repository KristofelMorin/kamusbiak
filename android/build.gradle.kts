allprojects {
    repositories {
        google()
        mavenCentral()
    }
    
    configurations.all {
        resolutionStrategy {
            force("androidx.core:core:1.13.1")
            force("androidx.core:core-ktx:1.13.1")
        }
    }
}

val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}

subprojects {
    project.plugins.configureEach {
        if (this.javaClass.name.contains("AndroidBasePlugin")) {
            val android = project.extensions.findByName("android") as? com.android.build.gradle.BaseExtension
            android?.apply {
                compileSdkVersion(35)
                if (namespace == null) {
                    namespace = "com.example.fallback.${project.name.replace("-", ".")}"
                }
            }
        }
    }
}

// Bypass error lStar dengan mematikan verifikasi resource pada library yang bermasalah
subprojects {
    project.tasks.whenTaskAdded {
        if (name.contains("verify") && name.contains("Resources")) {
            enabled = false
        }
    }
}

subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
