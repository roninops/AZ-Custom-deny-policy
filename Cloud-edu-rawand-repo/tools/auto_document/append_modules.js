const fs = require('fs');
const path = require('path');

// Function to extract Terraform modules from a file
function extractModulesFromFile(filePath) {
    const fileContent = fs.readFileSync(filePath, 'utf8');
    const modules = [];

    // Regular expression to match module blocks
    const regex = /module\s+"([^"]+)"\s+{([^}]+)}/g;

    // Extracting modules using regex
    let match;
    while ((match = regex.exec(fileContent)) !== null) {
        const moduleName = match[1];

        // Extracting source parameter from the module block
        const blockContent = match[2];
        const sourceMatch = /source\s*=\s*"([^"]+)"/m.exec(blockContent);

        if (sourceMatch) {
            const source = sourceMatch[1];
            modules.push({ moduleName, source });
        }
    }

    return modules;
}

// Function to extract Terraform modules from all files in a directory
function extractModulesFromDirectory(directory) {
    const modulesByFile = [];

    // Get all files in the directory
    const files = fs.readdirSync(directory, { withFileTypes: true });

    // Loop through each file/directory in the directory
    for (const file of files) {
        const filePath = path.join(directory, file.name);

        // If it's a directory, recursively call the function
        if (file.isDirectory()) {
            modulesByFile.push(...extractModulesFromDirectory(filePath));
        } else {
            // If it's a .tf file, extract modules
            if (file.name.endsWith('.tf')) {
                const modules = extractModulesFromFile(filePath);
                if (modules.length > 0) {
                    modulesByFile.push({ file: filePath, modules });
                }
            }
        }
    }

    return modulesByFile;
}

// Main function to execute the script
function main() {
    const parentDirectory = '../'; // Assuming the script is executed from a child directory
    const rootDirectory = path.resolve(__dirname, parentDirectory); // Get the absolute path of the parent directory

    // Extract Terraform modules from the root directory
    const allModules = extractModulesFromDirectory(rootDirectory);

    // Generate markdown for Terraform modules
    let output = "## Terraform Modules\n";
    allModules.forEach(({ file, modules }) => {
        const fileName = path.basename(file); // Extract only the last part of the file path
        const parentFolder = path.basename(path.dirname(file)); // Extract parent folder name
        output += `### ${parentFolder}/${fileName}\n`; // Include parent folder name along with the file name in output
        output += "| Module Name | Source |\n";
        output += "| --- | --- |\n";
        modules.forEach(module => {
            const sourceLink = module.source.replace(/^git::/, 'https://');
            output += `| [${module.moduleName}](${sourceLink}) | ${module.source.replace(/^git::/, '')} |\n`;
        });
        output += '\n';
    });

    // Append the output to the README.md file
    const readmePath = path.join(rootDirectory, 'README.md');
    fs.appendFileSync(readmePath, output, 'utf8');
}

// Execute the main function
main();
