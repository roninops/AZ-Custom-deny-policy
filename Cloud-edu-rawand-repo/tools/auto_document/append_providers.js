const fs = require('fs');
const path = require('path');
const { spawnSync } = require('child_process');

// Function to search for provider blocks within a required_providers block
function findProviderBlocks(requiredProvidersBlock, filePath, readmeFilePath) {
    try {
        // Regular expression to match each provider block within required_providers
        const providerRegex = /(\w+)\s*=\s*{[^}]*?source\s*=\s*"([^"]+)"[^}]*?version\s*=\s*"([^"]+)"/g;
        // Initialize a flag to track if any providers were found in the block
        let foundProviders = false;
        // Initialize an array to store provider details
        const providers = [];
        // Loop through each match found by the regular expression
        let match;
        while ((match = providerRegex.exec(requiredProvidersBlock)) !== null) {
            // Set the flag to indicate that providers were found
            foundProviders = true;
            // Extract the provider details
            const providerName = match[1];
            const source = match[2];
            const version = match[3];
            // Add the provider details to the array
            providers.push([providerName, source, version]);
        }
        // If providers were found, output them in a Markdown table
        if (foundProviders) {
            // Output the file name with the parent folder name
            const parentFolderName = path.basename(path.dirname(filePath));
            const fileTitle = `### ${parentFolderName}/${path.basename(filePath)}`;
            const tableHeader = `| Provider Name | Source | Version |\n| --- | --- | --- |\n`;
            
            // Use a for loop to iterate over providers
            (async () => {
                let tableContent = '';
                for (let i = 0; i < providers.length; i++) {
                    const provider = providers[i];
                    // Extract the version from provider[2] and format it
                    let providerVersion = provider[2].replace(/[^\d.]/g, '');
                    // If the version number contains only one period, append '.0'
                    if (providerVersion.split('.').length === 2) {
                        providerVersion += '.0';
                    }
                    // Format the Provider Name cell as a Markdown link
                    const providerNameMarkdown = `[${provider[0]}](https://registry.terraform.io/providers/hashicorp/${provider[0]}/${providerVersion}/docs)`;
                    // Append the row to the table content
                    tableContent += `| ${providerNameMarkdown} | ${provider[1]} | ${provider[2]} |\n`;
                }
                // Append the content to the README.md file
                fs.appendFileSync(readmeFilePath, `${fileTitle}\n${tableHeader}${tableContent}\n`);
            })();
        }
        
        
        
    } catch (err) {
        // Log an error message if an exception occurs during parsing
        console.error(`Error parsing provider blocks: ${err}`);
    }
}

function callScript(scriptPath, args) {
    const result = spawnSync('node', [scriptPath, ...args], { encoding: 'utf-8' });
    if (result.error) {
        console.error('Error executing script:', result.error);
        process.exit(1);
    }
    return result.stdout.trim();
}
// Function to search for provider blocks in a directory and its subdirectories
function searchForProviderBlocks(directoryPath, readmeFilePath) {
    try {
        // Read the contents of the directory
        const files = fs.readdirSync(directoryPath);
        // Iterate through the files
        files.forEach((file) => {
            // Get the full path of the file
            const filePath = path.join(directoryPath, file);
            // Check if the file is a directory
            if (fs.statSync(filePath).isDirectory()) {
                // Recursively call searchForProviderBlocks for the subdirectory
                searchForProviderBlocks(filePath, readmeFilePath);
            } else if (file.endsWith('.tf')) {
                // If the file is a .tf file, read its content and search for provider blocks
                const fileContent = fs.readFileSync(filePath, 'utf8');
                findProviderBlocks(fileContent, filePath, readmeFilePath);
            }
        });
    } catch (err) {
        // Log an error message if there's an issue reading the directory
        console.error(`Error reading directory: ${directoryPath}`, err);
    }
}

// Get the current directory of the script
const currentDir = __dirname;
// Navigate to the parent directory
const parentDir = path.resolve(currentDir, '..');
// Path to the README.md file in the parent directory
const readmeFilePath = path.join(parentDir, 'README.md');

// Output the initial Markdown header
const initialHeader = `## Required Providers\n`;
// Write the initial header to the README.md file
fs.appendFileSync(readmeFilePath, initialHeader);

// Call the function to search for provider blocks in the parent directory and its subdirectories
searchForProviderBlocks(parentDir, readmeFilePath);