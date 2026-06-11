allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

fun Project.fallbackNamespace(): String {
    val raw = "${group}.${name}"
    val cleaned = raw
        .replace(Regex("[^A-Za-z0-9_.]"), "_")
        .trim('.','_')
    return if (cleaned.isBlank()) "com.wisperia.generated" else cleaned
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

subprojects {
    pluginManager.withPlugin("com.android.library") {
        val androidExt = extensions.findByName("android") ?: return@withPlugin
        val getNamespace = androidExt.javaClass.methods.firstOrNull {
            it.name == "getNamespace" && it.parameterCount == 0
        } ?: return@withPlugin
        val setNamespace = androidExt.javaClass.methods.firstOrNull {
            it.name == "setNamespace" && it.parameterCount == 1
        } ?: return@withPlugin

        val currentNamespace = getNamespace.invoke(androidExt) as? String
        if (currentNamespace.isNullOrBlank()) {
            setNamespace.invoke(androidExt, fallbackNamespace())
        }
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
