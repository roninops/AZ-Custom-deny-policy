const fs = require('fs');
const path = require('path');
const { spawnSync } = require('child_process');

// List of resources to ignore
const resourcesToIgnore = ['azurerm_role_assignment'];

// Function to extract resources from a Terraform file
function extractResources(filePath) {
    const resources = [];
    const dataObjects = [];
    
    // Check if filePath is a file
    if (fs.statSync(filePath).isFile()) {
        const content = fs.readFileSync(filePath, 'utf8');
        const pattern = /resource\s+"([^"]+)"\s+"([^"]+)"\s+{/g;
        const dataPattern = /data\s+"([^"]+)"\s+"([^"]+)"\s+{/g;
        let match;

        while ((match = pattern.exec(content)) !== null) {
            let resourceType = match[1];
            const firstPart = resourceType.split('_')[0];
            const resourceTypeName = resourceType.substring(resourceType.indexOf('_') + 1);
            const resourceName = match[2];

            // Check if the resource should be ignored
            if (!resourcesToIgnore.includes(resourceType)) {
                switch (firstPart) {
                    case 'azurerm':
                    case 'azuread':
                    case 'tls':
                        const version_script = path.resolve(__dirname, 'get_provider_version.js');
                        const returned_version = callScript(version_script, [firstPart]);
                        resources.push(`|[${resourceType}](https://registry.terraform.io/providers/hashicorp/${firstPart}/${returned_version}/docs/resources/${resourceTypeName})|${resourceName}|resource|`);
                        break;
                    default:
                        resources.push(`|${resourceType}|${resourceName}|resource|`);
                        break;
                }
            }
        }

        while ((match = dataPattern.exec(content)) !== null) {
            let resourceType = match[1];
            const firstPart = resourceType.split('_')[0];
            const resourceTypeName = resourceType.substring(resourceType.indexOf('_') + 1);
            const resourceName = match[2];

            // Check if the resource should be ignored
            if (!resourcesToIgnore.includes(resourceType)) {
                switch (firstPart) {
                    case 'azurerm':
                    case 'azuread':
                    case 'tls':
                        const version_script = path.resolve(__dirname, 'get_provider_version.js');
                        const returned_version = callScript(version_script, [firstPart]);
                        dataObjects.push(`|[${resourceType}](https://registry.terraform.io/providers/hashicorp/${firstPart}/${returned_version}/docs/data-sources/${resourceTypeName})|${resourceName}|data|`);
                        break;
                    default:
                        dataObjects.push(`|${resourceType}|${resourceName}|data|`);
                        break;
                }
            }
        }
    } else {
        console.error(`${filePath} is not a file.`);
    }
    
    return { resources: resources.sort(), dataObjects: dataObjects.sort() };
}

// Function to traverse directories and extract resources
function listResourcesInTerraformProject(parentDir) {
    const allFolders = {};

    // Initialize parent folder with its name
    const parentFolderName = path.basename(parentDir);
    allFolders[parentFolderName] = { resources: [], dataObjects: [] };

    const traverseDirectory = (directory) => {
        const files = fs.readdirSync(directory, { withFileTypes: true });

        files.forEach(file => {
            const filePath = path.join(directory, file.name);
            if (file.isFile() && path.extname(filePath) === '.tf') {
                const folderName = directory === parentDir ? parentFolderName : path.basename(directory);
                if (!allFolders[folderName]) {
                    allFolders[folderName] = { resources: [], dataObjects: [] };
                }
                const extracted = extractResources(filePath);
                allFolders[folderName].resources.push(...extracted.resources);
                allFolders[folderName].dataObjects.push(...extracted.dataObjects);
            } else if (file.isDirectory()) {
                traverseDirectory(filePath); // Recursively traverse subdirectories
            }
        });
    };

    // Start search from the parent directory
    traverseDirectory(parentDir);

    return allFolders;
}




// Function to append content to a file
function appendToReadme(filePath, markdownContent) {
    fs.appendFileSync(filePath, markdownContent);
}

// Function to execute a script and return the result
function callScript(scriptPath, args) {
    const result = spawnSync('node', [scriptPath, ...args], { encoding: 'utf-8' });
    if (result.error) {
        console.error('Error executing script:', result.error);
        process.exit(1);
    }
    return result.stdout.trim();
}

// Main Script Execution
if (require.main === module) {
    const scriptDir = path.dirname(__filename);
    const parentDir = path.resolve(scriptDir, '..');
    const allFolders = listResourcesInTerraformProject(parentDir);
    const readmePath = path.resolve(scriptDir, '..', 'README.md');
    let markdownContent = `## Resources and Data Objects\n`;

    for (const folderName in allFolders) {
        const folder = allFolders[folderName];
        if (folder.resources.length > 0) {
            markdownContent += `## \\${folderName}\n`;
            if (folder.resources.length > 0) {
                markdownContent += '| Resource | Name | Type |\n';
                markdownContent += '| -------- | ---- | ---- |\n';
                folder.resources.forEach(resource => {
                    markdownContent += `${resource}\n`;
                });
                markdownContent += '\n';
            }
            if (folder.dataObjects.length > 0) {
                markdownContent += '| Data Object | Name | Type |\n';
                markdownContent += '| ----------- | ---- | ---- |\n';
                folder.dataObjects.forEach(dataObject => {
                    markdownContent += `${dataObject}\n`;
                });
            }
            markdownContent += '\n';
        }
    }
    // Append markdownContent to README file after processing all folders
    appendToReadme(readmePath, markdownContent);
}
