// ============================================================
//  karate-config.js
//  Global configuration — loaded automatically before every feature.
//  Switch environments: mvn test -Denv=dev | qa | prod
// ============================================================
function fn() {

    // ── Environment resolution ────────────────────────────────
    var env = karate.env || 'dev';
    karate.log('▶ Active environment:', env);

    // ── Base config object (shared across envs) ───────────────
    var config = {
        env:          env,
        readTimeout:  10000,
        connectTimeout: 8000,

        // ReqRes — primary target
        baseUrl:      'https://reqres.in/api',

        // JSONPlaceholder — secondary target
        jpUrl:        'https://jsonplaceholder.typicode.com',

        // Simulated auth token (ReqRes returns real tokens on /login)
        authToken:    'Bearer QpwL5tpe83ilfN2',

        // Default headers applied globally
        defaultHeaders: {
            'Content-Type': 'application/json',
            'Accept':       'application/json',
            'x-api-key':    'karate-demo-key'
        }
    };

    // ── Per-environment overrides ─────────────────────────────
    if (env === 'qa') {
        config.baseUrl = 'https://reqres.in/api';
        config.readTimeout = 15000;
    }

    if (env === 'prod') {
        config.baseUrl = 'https://reqres.in/api';
        config.readTimeout = 20000;
    }

    // ── Global karate settings ────────────────────────────────
    karate.configure('connectTimeout', config.connectTimeout);
    karate.configure('readTimeout',    config.readTimeout);

    // Apply default headers to every request automatically
    karate.configure('headers', config.defaultHeaders);

    // SSL — trust all certs in non-prod
    if (env !== 'prod') {
        karate.configure('ssl', true);
    }

    // Pretty-print all JSON responses in logs
    karate.configure('logPrettyRequest',  true);
    karate.configure('logPrettyResponse', true);

    // ── Reusable utility functions ────────────────────────────
    // Generate random email for test data
    config.randomEmail = function() {
        return 'testuser_' + Date.now() + '@qatest.com';
    };

    // Generate epoch timestamp
    config.timestamp = function() {
        return new Date().toISOString();
    };

    karate.log('✔ Config loaded for env:', env, '| Base URL:', config.baseUrl);
    return config;
}
