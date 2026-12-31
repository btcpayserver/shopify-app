const express = require('express');
const { spawn } = require('child_process');

const app = express();
app.use(express.json());

const unsafe = /[|\r\n"\\]/;
const isSafe = (v) => typeof v === 'string' && !unsafe.test(v);

app.post('/deploy', (req, res) => {
    const { clientId, appName, pluginUrl, cliToken } = req.body;
    if (typeof clientId !== 'string' || !/^[a-f0-9]{32}$/.test(clientId)
        || !isSafe(appName) || !isSafe(pluginUrl)) {
        return res.status(400).type('text/plain').send('Invalid input\n');
    }
    const process = spawn('bash', ['/app/deploy.sh'],
        {
            env: 
            {
                "SHOPIFY_SERVICE_ACCOUNT_TOKEN":  cliToken,
                "CLIENT_ID": clientId,
                "PLUGIN_URL": pluginUrl,
                "APP_NAME": appName
            }
        });
    res.setHeader('Content-Type', 'text/plain');
    process.stdout.on('data', (data) => {
        res.write(data.toString()); // Stream stdout
    });

    process.stderr.on('data', (data) => {
        res.write(data.toString()); // Stream stderr
    });

    process.on('close', (code) => {
        res.end(`\nProcess exited with code ${code}\n`);
    });
    });

app.listen(5000, () => console.log('Server running on port 5000'));
