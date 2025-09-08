#!/usr/bin/env bash
set -e
echo "==> Hora/host:"; date; hostname
echo "==> Google HTML:"; ls -l google*.html 2>/dev/null || echo "OK (não encontrado)"
echo "==> WP admins:"; wp user list --role=administrator --fields=ID,user_login,user_email,registered
echo "==> Core checksums:"; wp core verify-checksums || true
echo "==> Plugins divergentes:"; wp plugin verify-checksums --all || true
echo "==> Site URLs:"; wp option get home; wp option get siteurl
echo "==> Plugins suspeitos (redirect):"; wp plugin list | egrep -i 'redirect|redir|301|seo' || true
echo "==> MU/drop-ins:"; ls -la wp-content/mu-plugins/ 2>/dev/null || true; ls -la wp-content/ | egrep 'db\.php|object-cache\.php|advanced-cache\.php' || true
echo "==> PHP em uploads:"; find wp-content/uploads -type f -iregex '.*\.\(php\|phtml\|php[0-9]\)$' -ls || true
echo "==> Padrões maliciosos:"; grep -RInE "eval\(|assert\(|preg_replace\(.*\/e|create_function|passthru\(|shell_exec\(|system\(|proc_open\(|popen\(|gzinflate|gzuncompress|str_rot13|base64_decode\s*\(\s*\$_(POST|REQUEST|COOKIE)" public_html || true
echo "==> .user.ini/prepend:"; grep -RIn "auto_prepend_file" public_html || true
echo "==> .htaccess redirects:"; grep -nE "Rewrite(Cond|Rule)|Redirect" .htaccess || true
echo "==> Cron suspeito:"; wp cron event list | egrep -i 'exec|shell|eval|base64|redir|cron|task|update' || true
echo "==> Últimos alterados (7d):"; find public_html -type f -mtime -7 -ls | sort -k7,8 | tail -n 50
echo "==> FIM"
