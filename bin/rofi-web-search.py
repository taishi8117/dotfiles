#!/usr/bin/env python3

import json
import re
import urllib.parse
import urllib.request
import sys
import os
import datetime
import gzip

import subprocess as sp

import html
import shlex


################################################################################
#####                      C O N F I G U R A T I O N                      ######
################################################################################
SEARCH_ENGINE = 'google'            # or 'duckduckgo'
BROWSER = 'chrome'                  # or 'firefox', 'chromium', 'brave', 'lynx'
TERMINAL = ['gnome-terminal', '--'] # or ['st', '-e'] or something like that
################################################################################


PREFIX = {
    'def': ('Merriam-Webster', 'https://www.merriam-webster.com/dictionary/'),
    'en': ('Google English', 'https://www.google.com/search?lr=lang_en&q='),
    'jp': ('Google Japanese', 'https://www.google.com/search?lr=lang_ja&q='),
    'd': ('Duckduckgo', 'https://duckduckgo.com/?q='),
    'map': ('Google Maps', 'https://www.google.com/maps/search/'),
    'eth': ('Etherscan', 'https://etherscan.io/search?q=')
}

def open_url(url):
    # WEB_SEARCH_BROWSER, when set, is the command to open URLs with (Orion's
    # sway/web-search: Chrome in the main profile); else BROWSER's.
    override = os.environ.get('WEB_SEARCH_BROWSER')
    if override:
        cmd = [os.path.expanduser(c) for c in shlex.split(override)] + [url]
    else:
        cmd = CONFIG['BROWSER_PATH'][BROWSER] + [url]
    # On Sway, start the browser through the compositor so it gets the
    # session's environment: rofi may run under XWayland (for input methods),
    # and a browser started from it would too, drawn blurry when scaled.
    if os.environ.get('SWAYSOCK'):
        cmd = ['swaymsg', 'exec', ' '.join(shlex.quote(c) for c in cmd)]
    sp.Popen(cmd, stdout=sp.DEVNULL, stderr=sp.DEVNULL, shell=False)


def print_prefix_list():
    print('!!-- PREFIX LIST:')

    keys = sorted(PREFIX.keys())
    for key in keys:
        print(f'!!-- {key.rjust(3)}: {PREFIX[key][0]}')


def check_prefix(search_string):
    for key in PREFIX.keys():
        if search_string.startswith(f'{key} '):
            return True
    return False


def handle_prefix(search_string):
    # defaults to ddg
    search_url = PREFIX['d']
    term = ''

    for key in PREFIX.keys():
        if search_string.startswith(f'{key} '):
            search_url = PREFIX[key][1]
            term = search_string[len(key) + 1:]
            break

    url = search_url + urllib.parse.quote_plus(term)
    open_url(url)


CONFIG = {
    'BROWSER_PATH' : {
        'chrome' : ['google-chrome'],
        'firefox' : ['firefox'],
        'chromium' : ['chromium-browser'],
        'brave' : ['brave-browser'],
        'lynx' : TERMINAL + ['lynx']
    },
    'USER_AGENT' : {
        'chrome' : 'Mozilla/5.0 (X11; Fedora; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/77.0.3865.90 Safari/537.36',
        'firefox' : 'Mozilla/5.0 (X11; Fedora; Linux x86_64; rv:69.0) Gecko/20100101 Firefox/69.0',
        'chromium' : 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Ubuntu Chromium/76.0.3809.100 Chrome/76.0.3809.100 Safari/537.36',
        'brave' : 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/77.0.3865.120 Safari/537.36',
        'lynx' : 'Lynx/2.8.9rel.1 libwww-FM/2.14 SSL-MM/1.4.1 OpenSSL/1.1.1d'
    },
    'SEARCH_ENGINE_NAME' : {
        'google' : 'Google',
        'duckduckgo' : 'DuckDuckGo'
    },
    'SEARCH_URL' : {
        'google' : 'https://www.google.com/search?q=',
        'duckduckgo' : 'https://duckduckgo.com/?q='
    },
    'SUGGESTION_URL' : {
        'google' : 'https://www.google.com/complete/search?',
        'duckduckgo' : 'https://duckduckgo.com/ac/?'
    }
}

def cleanhtml(txt):
    return re.sub(r'<.*?>', '', txt)

def fetch_suggestions(search_string):
    if SEARCH_ENGINE == 'google':
        r = {
            'q' : search_string,
            'cp' : '11',
            'client' : 'psy-ab',
            'xssi' : 't',
            'gs_ri' : 'gws-wiz',
            'hl' : 'en-IT',
            'authuser' : '0'
        }
        url = CONFIG['SUGGESTION_URL'][SEARCH_ENGINE] + urllib.parse.urlencode(r)
        headers = {
            'sec-fetch-mode' : 'cors',
            'dnt' : '1',
            'accept-encoding' : 'gzip',
            'accept-language' : 'en-US;q=0.9,en;q=0.8',
            'pragma' : 'no-cache',
            'user-agent' : CONFIG['USER_AGENT'][BROWSER],
            'accept' : '*/*',
            'cache-control' : 'no-cache',
            'authority' : 'www.google.com',
            'referer' : 'https://www.google.com/',
            'sec-fetch-site' : 'same-origin'
        }
        req = urllib.request.Request(url, headers=headers, method='GET')

        reply_data = gzip.decompress(urllib.request.urlopen(req).read()).split(b'\n')[1]
        reply_data = json.loads(reply_data)
        return [ cleanhtml(res[0]).strip() for res in reply_data[0] ]
    else:   # 'duckduckgo'
        if search_string.startswith('!'):
            bang_search = True
            search_string = search_string.lstrip('!')
        else:
            bang_search = False
        r = {
            'q' : search_string,
            'callback' : 'autocompleteCallback',
            'kl' : 'wt-wt',
            '_' : str(int((datetime.datetime.now().timestamp())*1000))
        }
        url = CONFIG['SUGGESTION_URL'][SEARCH_ENGINE] + urllib.parse.urlencode(r)
        if bang_search:
            url = url.replace('?q=', '?q=!')
        headers = {
            'pragma' : 'no-cache',
            'dnt' : '1',
            'accept-encoding' : 'gzip',
            'accept-language' : 'en-US;q=0.9,en;q=0.8',
            'user-agent' : CONFIG['USER_AGENT'][BROWSER],
            'sec-fetch-mode' : 'no-cors',
            'accept' : '*/*',
            'cache-control' : 'no-cache',
            'authority' : 'duckduckgo.com',
            'referer' : 'https://duckduckgo.com/',
            'sec-fetch-site' : 'same-origin',
        }
        req = urllib.request.Request(url, headers=headers, method='GET')
        reply_data = gzip.decompress(urllib.request.urlopen(req).read()).decode('utf8')
        reply_data = json.loads(re.match(r'autocompleteCallback\((.*)\);', reply_data).group(1))
        return [ cleanhtml(res['phrase']).strip() for res in reply_data ]

def main():
    search_string = html.unescape((' '.join(sys.argv[1:])).strip())

    if check_prefix(search_string):
        handle_prefix(search_string)
    elif search_string.endswith('!'):
        search_string = search_string.rstrip('!').strip()
        results = fetch_suggestions(search_string)
        for r in results:
            print(html.unescape(r))
    elif search_string == '':
        print('!!-- Search with %s' % CONFIG['SEARCH_ENGINE_NAME'][SEARCH_ENGINE])
        print('!!-- Close with "!" to get search suggestions')
        print_prefix_list()
    else:
        url = CONFIG['SEARCH_URL'][SEARCH_ENGINE] + urllib.parse.quote_plus(search_string)
        open_url(url)

def validate_config(c):
    if type(c) != dict:
        print('Configuration file must be a JSON object', file=sys.stderr)
        sys.exit(1)
    for k in ('SEARCH_ENGINE', 'BROWSER', 'TERMINAL'):
        if k not in c:
            print('Configuration file is missing %s' % k, file=sys.stderr)
            sys.exit(1)
    for k in ('SEARCH_ENGINE', 'BROWSER'):
        if type(c[k]) != str:
            print('Configuration Error: The value of %s must be a string' % k, file=sys.stderr)
    if type(c['TERMINAL']) != list:
        print('Configuration Error: The value of TERMINAL must be a list of strings', file=sys.stderr)
        sys.exit(1)
    for x in c['TERMINAL']:
        if type(x) != str:
            print('Configuration Error: The value of TERMINAL must be a list of strings', file=sys.stderr)
            sys.exit(1)

if __name__ == "__main__":
    try:
        fname = os.path.expanduser('~/.config/rofi-web-search/config.json')
        if os.path.exists(fname):
            try:
                config = json.loads(open(fname, 'r').read())
            except json.JSONDecodeError:
                print('Configuration file %s is not a valid JSON' % fname, file=sys.stderr)
                sys.exit(1)
            validate_config(config)
            SEARCH_ENGINE = config['SEARCH_ENGINE']
            BROWSER = config['BROWSER']
            TERMINAL = config['TERMINAL']
        else:
            # Create default config
            config = {
                    'SEARCH_ENGINE' : SEARCH_ENGINE,
                    'BROWSER' : BROWSER,
                    'TERMINAL' : TERMINAL
                }
            os.makedirs(os.path.dirname(fname))
            f = open(fname, 'w')
            f.write(json.dumps(config, indent=4))
            f.write('\n')
            f.close()
        main()
    except:
        sys.exit(1)
