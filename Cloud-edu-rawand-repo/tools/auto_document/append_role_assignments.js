const fs = require('fs');
const path = require('path');

// Function to extract role assignments from Terraform files
function extractRoleAssignmentsFromFile(filePath) {
    const fileContent = fs.readFileSync(filePath, 'utf8');
    const roleAssignments = [];

    // Regular expression to match role assignment resource block
    const regex = /resource\s+"azurerm_role_assignment"\s+"([^"]+)"\s+{/g;

    // Extracting role assignments using regex
    let match;
    while ((match = regex.exec(fileContent)) !== null) {
        const resourceReferenceName = match[1];

        // Extracting scope, role definition name, and principal ID from the role assignment block
        const blockContent = fileContent.substring(match.index);
        const scopeMatch = /scope\s*=\s*(("[^"]+"|[^\s]+))/m.exec(blockContent);
        const roleDefinitionNameMatch = /role_definition_name\s*=\s*(("[^"]+"|[^\s]+))/m.exec(blockContent);
        const principalIdMatch = /principal_id\s*=\s*(("[^"]+"|[^\s]+))/m.exec(blockContent);

        if (scopeMatch && roleDefinitionNameMatch && principalIdMatch) {
            const scope = scopeMatch[1].replace(/"/g, ''); // Remove quotes if present
            const roleDefinitionName = roleDefinitionNameMatch[1].replace(/"/g, ''); // Remove quotes if present
            const principalId = principalIdMatch[1].replace(/"/g, ''); // Remove quotes if present
            roleAssignments.push({ resourceReferenceName, scope, roleDefinitionName, principalId });
        }
    }

    return roleAssignments;
}

// Function to extract role assignments from all Terraform files in a directory
function extractRoleAssignmentsFromDirectory(directory, parentFolder) {
    let output = '';
    // Get all files in the directory
    const files = fs.readdirSync(directory, { withFileTypes: true });

    // Loop through each file/directory in the directory
    for (const file of files) {
        const filePath = path.join(directory, file.name);

        // If it's a directory, recursively call the function
        if (file.isDirectory()) {
            output += extractRoleAssignmentsFromDirectory(filePath, file.name);
        } else {
            // If it's a .tf file, extract role assignments
            if (file.name.endsWith('.tf')) {
                const roleAssignmentsFromFile = extractRoleAssignmentsFromFile(filePath);
                if (roleAssignmentsFromFile.length > 0) {
                    // Output the current folder and file being searched
                    output += `### ${parentFolder}/${file.name}\n`;
                    // Output role assignments found in the file
                    output += "| Resource Reference Name | Scope | Role Definition Name | Principal ID |\n";
                    output += "| --- | --- | --- | --- |\n";
                    for (const roleAssignment of roleAssignmentsFromFile) {
                        output += `| ${roleAssignment.resourceReferenceName.replace(/\|/g, '\\|').replace(/\$\{|\}/g, '')} | ${roleAssignment.scope.replace(/\|/g, '\\|').replace(/\$\{|\}/g, '')} | ${roleAssignment.roleDefinitionName.replace(/\|/g, '\\|').replace(/\$\{|\}/g, '')} | ${roleAssignment.principalId.replace(/\|/g, '\\|').replace(/\$\{|\}/g, '')} |\n`;
                    }
                    output += '\n';
                }
            }
        }
    }
    return output;
}

// Main function to execute the script
function main() {
    const parentDirectory = '../'; // Assuming the script is executed from a child directory
    const rootDirectory = path.resolve(__dirname, parentDirectory); // Get the absolute path of the parent directory
    let output = extractRoleAssignmentsFromDirectory(rootDirectory, '');

    // Prepend the console log statement to the output
    output = "## Role assignments and Service Principals\n" + output;

    // Append the output to the README.md file
    const readmePath = path.join(rootDirectory, 'README.md');
    fs.appendFileSync(readmePath, output, 'utf8');
}

// Execute the main function
main();
