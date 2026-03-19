allprojects {
    repositories {
        google()
        mavenCentral()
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
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}

// Workaround: AGP 8.x requires `namespace` in all library modules.
// Older packages (isar_flutter_libs, flutter_gemma) pre-date this requirement.
// Uses plugins.withId so it runs at plugin-application time, not after evaluation.
allprojects {
    plugins.withId("com.android.library") {
        extensions.configure<com.android.build.gradle.LibraryExtension> {
            if (namespace.isNullOrEmpty()) {
                namespace = project.group.toString().takeIf { it.isNotBlank() }
                    ?: "com.${project.name.replace("-", "_").replace(".", "_")}"
            }
        }
    }
}
