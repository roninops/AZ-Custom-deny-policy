const { exec } = require('child_process');

// Function to run a script without displaying output
function runScript(scriptName) {
    return new Promise((resolve, reject) => {
        exec(`node ${scriptName}`, (error, stdout, stderr) => {
            if (error) {
                console.error(`Error running ${scriptName}: ${error.message}`);
                reject(error);
            }
            if (stderr) {
                console.error(`stderr while running ${scriptName}: ${stderr}`);
                reject(stderr);
            }
            resolve();
        });
    });
}

// Function to run all scripts sequentially
async function runAllScripts() {
    try {
        await runScript('append_providers.js');
        await runScript('append_role_assignments.js');
        await runScript('append_resources.js');
        await runScript('append_modules.js');
        //await runScript('append_.js');
        console.log('All scripts have been executed.');
    } catch (error) {
        console.error('An error occurred:', error);
    }
}

// Run all scripts
runAllScripts();