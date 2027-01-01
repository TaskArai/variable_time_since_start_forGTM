___TERMS_OF_SERVICE___

By creating or modifying this file you agree to Google Tag Manager's Community
Template Gallery Developer Terms of Service available at
https://developers.google.com/tag-manager/gallery-tos (or such other URL as
Google may provide), as modified from time to time.


___INFO___

{
  "type": "MACRO",
  "id": "cvt_temp_public_id",
  "version": 1,
  "securityGroups": [],
  "displayName": "Time Since Page or Session Start",
  "categories": [
    "ANALYTICS",
    "UTILITY"
  ],
  "description": "Returns the time since the page opened or the session started, as a number or a time range. Add it to a GA4 event tag to see how long users take to act.",
  "containerContexts": [
    "WEB"
  ]
}


___TEMPLATE_PARAMETERS___

[
  {
    "type": "SELECT",
    "name": "startPoint",
    "displayName": "Measure time since",
    "macrosInSelect": false,
    "selectItems": [
      {
        "value": "page",
        "displayValue": "This page opened (GTM start)"
      },
      {
        "value": "ga4Session",
        "displayValue": "GA4 session started"
      },
      {
        "value": "customSession",
        "displayValue": "Custom session started (needs the Session Start Cookie tag)"
      }
    ],
    "simpleValueType": true,
    "defaultValue": "page",
    "help": "Use \u003cstrong\u003eThis page opened\u003c/strong\u003e for time within one page. Use either session option to measure across pages."
  },
  {
    "type": "TEXT",
    "name": "measurementId",
    "displayName": "GA4 measurement ID (optional)",
    "simpleValueType": true,
    "valueHint": "G-XXXXXXXXXX",
    "help": "Set this if the site uses more than one GA4 property. If blank, the first session found is used.",
    "enablingConditions": [
      {
        "paramName": "startPoint",
        "paramValue": "ga4Session",
        "type": "EQUALS"
      }
    ]
  },
  {
    "type": "SELECT",
    "name": "outputFormat",
    "displayName": "Return as",
    "macrosInSelect": false,
    "selectItems": [
      {
        "value": "seconds",
        "displayValue": "Seconds (number, e.g. 8.8)"
      },
      {
        "value": "milliseconds",
        "displayValue": "Milliseconds (number, e.g. 8750)"
      },
      {
        "value": "range",
        "displayValue": "Time range (text, e.g. 2. 5-10s)"
      }
    ],
    "simpleValueType": true,
    "defaultValue": "seconds",
    "help": "Use a number for a GA4 custom metric. Use a time range for a GA4 custom dimension."
  },
  {
    "type": "TEXT",
    "name": "maxMinutes",
    "displayName": "Ignore values longer than (minutes, optional)",
    "simpleValueType": true,
    "valueHint": "e.g. 30",
    "help": "Returns undefined above this limit. Useful for excluding tabs left open."
  }
]


___SANDBOXED_JS_FOR_WEB_TEMPLATE___

// Returns the time elapsed since a start point, evaluated when a tag reads it.
const copyFromDataLayer = require('copyFromDataLayer');
const getCookieValues = require('getCookieValues');
const getTimestampMillis = require('getTimestampMillis');
const getType = require('getType');
const isConsentGranted = require('isConsentGranted');
const makeNumber = require('makeNumber');
const Math = require('Math');
const readAnalyticsStorage = require('readAnalyticsStorage');

const COOKIE_NAME = '_gtm_session_start';
const MIN_EPOCH_MS = 1000000000000;
const MAX_EPOCH_MS = 9999999999999;

// Accept only plausible epoch-millisecond values.
const toEpochMs = function(value, multiplier) {
  const type = getType(value);
  if (type !== 'number' && type !== 'string') return undefined;
  const ms = makeNumber(value) * multiplier;
  return ms >= MIN_EPOCH_MS && ms <= MAX_EPOCH_MS ? ms : undefined;
};

const getGa4SessionStart = function() {
  if (!isConsentGranted('analytics_storage')) return undefined;
  const storage = readAnalyticsStorage();
  const sessions = storage && storage.sessions;
  if (!sessions) return undefined;
  for (let i = 0; i < sessions.length; i++) {
    if (!data.measurementId || sessions[i].measurement_id === data.measurementId) {
      // GA4 session IDs are the session start time in seconds.
      const start = toEpochMs(sessions[i].session_id, 1000);
      if (start) return start;
    }
  }
  return undefined;
};

const getCustomSessionStart = function() {
  if (!isConsentGranted('analytics_storage')) return undefined;
  const values = getCookieValues(COOKIE_NAME) || [];
  for (let i = 0; i < values.length; i++) {
    const start = toEpochMs(values[i], 1);
    if (start) return start;
  }
  return undefined;
};

const getStart = function() {
  if (data.startPoint === 'ga4Session') return getGa4SessionStart();
  if (data.startPoint === 'customSession') return getCustomSessionStart();
  return toEpochMs(copyFromDataLayer('gtm.start'), 1);
};

const getRange = function(seconds) {
  if (seconds < 5) return '1. 0-5s';
  if (seconds < 10) return '2. 5-10s';
  if (seconds < 30) return '3. 10-30s';
  if (seconds < 60) return '4. 30-60s';
  if (seconds < 180) return '5. 1-3m';
  if (seconds < 600) return '6. 3-10m';
  if (seconds < 1800) return '7. 10-30m';
  if (seconds < 3600) return '8. 30-60m';
  return '9. 60m+';
};

const start = getStart();
if (!start) return undefined;

const elapsedMs = getTimestampMillis() - start;
if (elapsedMs < 0) return undefined;

const maxMinutes = makeNumber(data.maxMinutes);
if (maxMinutes > 0 && elapsedMs > maxMinutes * 60000) return undefined;

if (data.outputFormat === 'milliseconds') return elapsedMs;
if (data.outputFormat === 'range') return getRange(elapsedMs / 1000);
return Math.round(elapsedMs / 100) / 10;


___WEB_PERMISSIONS___

[
  {
    "instance": {
      "key": {
        "publicId": "read_data_layer",
        "versionId": "1"
      },
      "param": [
        {
          "key": "allowedKeys",
          "value": {
            "type": 1,
            "string": "specific"
          }
        },
        {
          "key": "keyPatterns",
          "value": {
            "type": 2,
            "listItem": [
              {
                "type": 1,
                "string": "gtm.start"
              }
            ]
          }
        }
      ]
    },
    "clientAnnotations": {
      "isEditedByUser": true
    },
    "isRequired": true
  },
  {
    "instance": {
      "key": {
        "publicId": "get_cookies",
        "versionId": "1"
      },
      "param": [
        {
          "key": "cookieAccess",
          "value": {
            "type": 1,
            "string": "specific"
          }
        },
        {
          "key": "cookieNames",
          "value": {
            "type": 2,
            "listItem": [
              {
                "type": 1,
                "string": "_gtm_session_start"
              }
            ]
          }
        }
      ]
    },
    "clientAnnotations": {
      "isEditedByUser": true
    },
    "isRequired": true
  },
  {
    "instance": {
      "key": {
        "publicId": "access_consent",
        "versionId": "1"
      },
      "param": [
        {
          "key": "consentTypes",
          "value": {
            "type": 2,
            "listItem": [
              {
                "type": 3,
                "mapKey": [
                  {
                    "type": 1,
                    "string": "consentType"
                  },
                  {
                    "type": 1,
                    "string": "read"
                  },
                  {
                    "type": 1,
                    "string": "write"
                  }
                ],
                "mapValue": [
                  {
                    "type": 1,
                    "string": "analytics_storage"
                  },
                  {
                    "type": 8,
                    "boolean": true
                  },
                  {
                    "type": 8,
                    "boolean": false
                  }
                ]
              }
            ]
          }
        }
      ]
    },
    "clientAnnotations": {
      "isEditedByUser": true
    },
    "isRequired": true
  },
  {
    "instance": {
      "key": {
        "publicId": "read_analytics_storage",
        "versionId": "1"
      },
      "param": []
    },
    "isRequired": true
  }
]


___TESTS___

scenarios:
- name: Page - seconds by default
  code: |-
    mock('getTimestampMillis', 1798761608750);
    mock('copyFromDataLayer', 1798761600000);
    const result = runCode({});
    assertThat(result).isEqualTo(8.8);
- name: Page - milliseconds
  code: |-
    mock('getTimestampMillis', 1798761608750);
    mock('copyFromDataLayer', 1798761600000);
    const result = runCode({startPoint: 'page', outputFormat: 'milliseconds'});
    assertThat(result).isEqualTo(8750);
- name: Page - range
  code: |-
    mock('getTimestampMillis', 1798761608750);
    mock('copyFromDataLayer', 1798761600000);
    const result = runCode({startPoint: 'page', outputFormat: 'range'});
    assertThat(result).isEqualTo('2. 5-10s');
- name: Page - rejects seconds instead of milliseconds
  code: |-
    mock('getTimestampMillis', 1798761608750);
    mock('copyFromDataLayer', 1798761600);
    const result = runCode({startPoint: 'page'});
    assertThat(result).isEqualTo(undefined);
- name: Page - rejects a start in the future
  code: |-
    mock('getTimestampMillis', 1798761608750);
    mock('copyFromDataLayer', 1798761609000);
    const result = runCode({startPoint: 'page'});
    assertThat(result).isEqualTo(undefined);
- name: Limit - above
  code: |-
    mock('getTimestampMillis', 1798761608750);
    mock('copyFromDataLayer', 1798761600000);
    const result = runCode({startPoint: 'page', maxMinutes: '0.1'});
    assertThat(result).isEqualTo(undefined);
- name: Limit - below
  code: |-
    mock('getTimestampMillis', 1798761608750);
    mock('copyFromDataLayer', 1798761600000);
    const result = runCode({startPoint: 'page', maxMinutes: '30'});
    assertThat(result).isEqualTo(8.8);
- name: GA4 session - first session
  code: |-
    mock('getTimestampMillis', 1798761608750);
    mock('isConsentGranted', true);
    mock('readAnalyticsStorage', {client_id: '1.2', sessions: [{measurement_id: 'G-AAA', session_id: '1798761000', session_number: 1}, {measurement_id: 'G-BBB', session_id: '1798761500', session_number: 2}]});
    const result = runCode({startPoint: 'ga4Session'});
    assertThat(result).isEqualTo(608.8);
- name: GA4 session - chosen measurement ID
  code: |-
    mock('getTimestampMillis', 1798761608750);
    mock('isConsentGranted', true);
    mock('readAnalyticsStorage', {client_id: '1.2', sessions: [{measurement_id: 'G-AAA', session_id: '1798761000', session_number: 1}, {measurement_id: 'G-BBB', session_id: '1798761500', session_number: 2}]});
    const result = runCode({startPoint: 'ga4Session', measurementId: 'G-BBB'});
    assertThat(result).isEqualTo(108.8);
- name: GA4 session - unknown measurement ID
  code: |-
    mock('getTimestampMillis', 1798761608750);
    mock('isConsentGranted', true);
    mock('readAnalyticsStorage', {client_id: '1.2', sessions: [{measurement_id: 'G-AAA', session_id: '1798761000', session_number: 1}, {measurement_id: 'G-BBB', session_id: '1798761500', session_number: 2}]});
    const result = runCode({startPoint: 'ga4Session', measurementId: 'G-ZZZ'});
    assertThat(result).isEqualTo(undefined);
- name: GA4 session - no consent
  code: |-
    mock('getTimestampMillis', 1798761608750);
    mock('isConsentGranted', false);
    const result = runCode({startPoint: 'ga4Session'});
    assertThat(result).isEqualTo(undefined);
- name: Custom session - seconds
  code: |-
    mock('getTimestampMillis', 1798761608750);
    mock('isConsentGranted', true);
    mock('getCookieValues', ['1798761300000']);
    const result = runCode({startPoint: 'customSession'});
    assertThat(result).isEqualTo(308.8);
- name: Custom session - range
  code: |-
    mock('getTimestampMillis', 1798761608750);
    mock('isConsentGranted', true);
    mock('getCookieValues', ['1798761300000']);
    const result = runCode({startPoint: 'customSession', outputFormat: 'range'});
    assertThat(result).isEqualTo('6. 3-10m');
- name: Custom session - no cookie
  code: |-
    mock('getTimestampMillis', 1798761608750);
    mock('isConsentGranted', true);
    mock('getCookieValues', []);
    const result = runCode({startPoint: 'customSession'});
    assertThat(result).isEqualTo(undefined);
- name: Custom session - broken cookie
  code: |-
    mock('getTimestampMillis', 1798761608750);
    mock('isConsentGranted', true);
    mock('getCookieValues', ['abc']);
    const result = runCode({startPoint: 'customSession'});
    assertThat(result).isEqualTo(undefined);
- name: Custom session - no consent
  code: |-
    mock('getTimestampMillis', 1798761608750);
    mock('isConsentGranted', false);
    const result = runCode({startPoint: 'customSession'});
    assertThat(result).isEqualTo(undefined);


___NOTES___

v1.0.0


