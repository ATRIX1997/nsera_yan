import com.android.build.gradle.LibraryExtension
import javax.xml.parsers.DocumentBuilderFactory
import org.jetbrains.kotlin.gradle.tasks.KotlinCompile

// Types AGP pour le correctif namespace (plugin résolu via apply false, sans appliquer la lib sur la racine).
plugins {
    id("com.android.library") apply false
}

allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

/** Lit l’attribut `package` sur l’élément racine du manifeste (AGP 8+ / plugins sans `namespace` dans leur build.gradle). */
fun Project.readAndroidManifestPackage(): String? {
    val manifest = file("src/main/AndroidManifest.xml")
    if (!manifest.exists()) return null
    return runCatching {
        val factory = DocumentBuilderFactory.newInstance()
        factory.isNamespaceAware = true
        val doc = factory.newDocumentBuilder().parse(manifest)
        val pkg = doc.documentElement?.getAttribute("package")?.trim().orEmpty()
        if (pkg.isEmpty()) null else pkg
    }.getOrNull()
}

val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val subProject = this
    val newSubprojectBuildDir: Directory = newBuildDir.dir(subProject.name)
    subProject.layout.buildDirectory.value(newSubprojectBuildDir)

    // AGP 8+ : exiger `namespace` sur les modules `com.android.library` (ex. isar_flutter_libs dans le cache Pub).
    // S’exécute au moment où le plugin est appliqué au sous-projet, avant la fin de l’évaluation du module.
    subProject.pluginManager.withPlugin("com.android.library") {
        subProject.extensions.configure<LibraryExtension>("android") {
            val current = namespace
            if (current.isNullOrBlank()) {
                val pkg = subProject.readAndroidManifestPackage()
                if (pkg != null) {
                    namespace = pkg
                    subProject.logger.lifecycle(
                        "[nsera/android] namespace déduit du manifeste pour '${subProject.path}' → $pkg",
                    )
                }
            }
        }
    }
}
subprojects {
    project.evaluationDependsOn(":app")
}

/// Plugins Pub souvent encore en Java 8 → avertissements « source value 8 is obsolete ».
/// Uniquement les modules `library` : le `:app` fixe déjà Java 17 dans app/build.gradle.kts
/// (reconfigurer `application` ici provoque « sourceCompatibility has been finalized »).
subprojects {
    pluginManager.withPlugin("com.android.library") {
        extensions.configure<LibraryExtension>("android") {
            compileOptions {
                sourceCompatibility = JavaVersion.VERSION_17
                targetCompatibility = JavaVersion.VERSION_17
            }
        }
    }
    tasks.withType<KotlinCompile>().configureEach {
        kotlinOptions.jvmTarget = JavaVersion.VERSION_17.toString()
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
