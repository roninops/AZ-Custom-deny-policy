const fs = require('fs');
const path = require('path');

// Function to search for the version parameter value within a specified provider block in a directory and its subdirectories
function searchForVersionParameterValue(directoryPath, providerToSearch) {
    try {
        // Read the contents of the directory
        const files = fs.readdirSync(directoryPath);
        // Iterate through the files
        for (const file of files) {
            // Get the full path of the file
            const filePath = path.join(directoryPath, file);
            // Check if the file is a directory
            if (fs.statSync(filePath).isDirectory()) {
                // Recursively call searchForVersionParameterValue for the subdirectory
                const value = searchForVersionParameterValue(filePath, providerToSearch);
                if (value !== null) {
                    return value; // Return value if found in subdirectory
                }
            } else if (file.endsWith('.tf')) {
                // If the file is a .tf file, read its content
                const fileContent = fs.readFileSync(filePath, 'utf8');
                // Regular expression to match the specified provider block and version parameter
                const providerRegex = new RegExp(`${providerToSearch}\\s*=(.|[\\r\\n])*?version\\s*=\\s*"([^"]+)"`, 's');
                const match = providerRegex.exec(fileContent);
                if (match) {
                    // Extract the version parameter value and trim it
                    let versionParameterValue = match[2].match(/\d+(\.\d+)*/)[0];
                    // Check if the version parameter value contains only one period
                    if (versionParameterValue.split('.').length === 2) {
                        versionParameterValue += '.0'; // Append '.0' if only one period
                    }
                    return versionParameterValue; // Return the trimmed and adjusted version parameter value
                }
            }
        }
        return null; // Return null if version parameter value not found in any file
    } catch (err) {
        console.error(`Error searching for version parameter value: ${err}`);
        return null;
    }
}

// Get the current directory of the script
const currentDir = __dirname;
// Navigate to the parent directory
const parentDir = path.resolve(currentDir, '..');

// Get the provider_to_search from command line arguments
const providerToSearch = process.argv[2];

if (!providerToSearch) {
    console.error('Usage: node script.js <provider_to_search>');
    process.exit(1);
}

// Call the function to search for version parameter value in the parent directory and its subdirectories
const versionParameterValue = searchForVersionParameterValue(parentDir, providerToSearch);
if (versionParameterValue) {
    console.log(`${versionParameterValue}`);
} else {
    console.log(`Version parameter value not found for ${providerToSearch}.`);
}
