import ballerina/io;
import ballerina/test;

// Reads the hand-edited module list, which lists a new module before the generated stdlib_modules.json does.
final readonly & ModuleNameList moduleNameList =
    check (check io:fileReadJson("../release/resources/module_list.json")).fromJsonWithType();
final readonly & string[] centralOnlyModules = moduleNameList.central_only_modules;

@test:Config
isolated function partitionByDistributionPackagingTest() {
    LibraryModulesByPackaging partitionedModules =
        partitionByDistributionPackaging(moduleNameList.library_modules, centralOnlyModules);

    string[] packagedModuleNames = from Module module in partitionedModules.packaged select module.name;
    string[] centralOnlyModuleNames = from Module module in partitionedModules.centralOnly select module.name;

    foreach string moduleName in centralOnlyModules {
        test:assertTrue(centralOnlyModuleNames.indexOf(moduleName) is int,
                string `${moduleName} should be classified as Central-only`);
        test:assertFalse(packagedModuleNames.indexOf(moduleName) is int,
                string `${moduleName} should not be classified as packed with the distribution`);
    }
    test:assertTrue(packagedModuleNames.indexOf(IO_MODULE) is int,
            string `${IO_MODULE} should be classified as packed with the distribution`);
    test:assertEquals(partitionedModules.packaged.length() + partitionedModules.centralOnly.length(),
            moduleNameList.library_modules.length());
}
