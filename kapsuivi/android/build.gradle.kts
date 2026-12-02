allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

// file_picker 11.x n'applique plus le plugin Kotlin lui-même (AGP 9 « built-in
// Kotlin »), alors que ce projet garde android.builtInKotlin=false (les autres
// plugins appliquent kotlin-android). Sans cela, ses sources Kotlin ne sont pas
// compilées. À retirer en passant à file_picker >= 12 (qui corrige ce cas).
subprojects {
    if (name == "file_picker") {
        plugins.withId("com.android.library") {
            apply(plugin = "org.jetbrains.kotlin.android")
            // Java du plugin en 17 : aligne la cible JVM de Kotlin.
            tasks.withType<org.jetbrains.kotlin.gradle.tasks.KotlinCompile>()
                .configureEach {
                    compilerOptions.jvmTarget.set(
                        org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
                    )
                }
        }
    }
}

// Force compileSdk 36 pour tous les sous-projets (plugins inclus)
subprojects {
    afterEvaluate {
        if (extensions.findByName("android") != null) {
            extensions.configure<com.android.build.gradle.BaseExtension> {
                compileSdkVersion(36)
            }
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
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
