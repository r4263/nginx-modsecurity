#!/bin/sh

FORCE_MODSEC_USAGE_NORMALIZED=$(echo "$FORCE_MODSEC_USAGE" | tr '[:upper:]' '[:lower:]')

if [ "$FORCE_MODSEC_USAGE_NORMALIZED" = "true" ]; then

    echo "=== Modsecurity + OWASP CRS deploy ==="

    if [ ! -f "/usr/lib/nginx/modules/ngx_http_modsecurity_module.so" ]; then
        echo "[MISSING] ngx_http_modsecurity_module.so → deploying"
        cp -af /opt/compiled_modules/ngx_http_modsecurity_module.so /usr/lib/nginx/modules
    else
        echo "[OK] ngx_http_modsecurity_module.so exists"
    fi

    DISABLED_MATCH_FILES=$(grep -rl "modsecurity off;" /etc/nginx)

    if [ -n "$DISABLED_MATCH_FILES" ]; then
        echo "[INFO] ModSecurity is disabled in the following files:"
        echo "$DISABLED_MATCH_FILES"
        echo "[INFO] FORCE_MODSEC_USAGE flag is set to TRUE, enabling..."

        for file in $DISABLED_MATCH_FILES; do
            sed -i 's/modsecurity off;/modsecurity on;/' "$file"
        done

    else
        ENABLED_MATCH_FILES=$(grep -rl "modsecurity on;" /etc/nginx)

        if [ -n "$ENABLED_MATCH_FILES" ]; then
            echo "[INFO] ModSecurity is already enabled in the following files:"
            echo "$ENABLED_MATCH_FILES"
        else
            echo "[WARNING] No ModSecurity directive found! Enabling globally..."

            # add modsec load_module if not present
            if ! grep -q 'ngx_http_modsecurity_module.so' /etc/nginx/nginx.conf; then
                sed -i '/^pid[[:space:]]/a load_module modules/ngx_http_modsecurity_module.so;' /etc/nginx/nginx.conf
            fi

            # declaring the "rules file"
            if ! grep -q 'modsecurity_rules_file' /etc/nginx/nginx.conf; then
                sed -i "$(printf '/^.*default_type[[:space:]]/a \\\n    modsecurity_rules_file %s;' "$MODSEC_PATH"/"$MODSEC_RULES_FILENAME")" /etc/nginx/nginx.conf
            fi

            # turning modsecurity on
            if ! grep -q '^modsecurity on;' /etc/nginx/nginx.conf; then
                sed -i "$(printf '/^.*default_type[[:space:]]/a \\\n    modsecurity on;')" /etc/nginx/nginx.conf
            fi


        fi
    fi

    if [ ! -f "$MODSEC_PATH/$MODSEC_RULES_FILENAME" ]; then
        echo "[MISSING] $MODSEC_PATH/$MODSEC_RULES_FILENAME → deploying"
        wget -q "$MODSEC_URI/modsecurity.conf-recommended" -O $MODSEC_PATH/$MODSEC_RULES_FILENAME
        sed -i 's/SecRuleEngine DetectionOnly/SecRuleEngine On/' $MODSEC_PATH/$MODSEC_RULES_FILENAME
    else
        echo "[OK] $MODSEC_PATH/$MODSEC_RULES_FILENAME exists"
    fi

    if [ ! -f "$MODSEC_PATH/unicode.mapping" ]; then
        echo "[MISSING] $MODSEC_PATH/unicode.mapping → deploying"
        wget -q "$MODSEC_URI/unicode.mapping" -O $MODSEC_PATH/unicode.mapping
    else
        echo "[OK] $MODSEC_PATH/unicode.mapping exists"
    fi

    # CRS
    if [ -z "$(ls -A "$CRS_PATH")" ]; then
        echo "[MISSING] No content at $CRS_PATH → cloning CRS repo"
        git clone --quiet --depth 1 $CRS_GIT_URI $CRS_PATH
    else
        echo "[OK] $CRS_PATH already has content..."
    fi

    if [ ! -f "$CRS_PATH/$CRS_SETUP_FILENAME" ]; then
        echo "[MISSING] $CRS_PATH/$CRS_SETUP_FILENAME → deploying"
        cp -af "$CRS_PATH/crs-setup.conf.example" "$CRS_PATH/$CRS_SETUP_FILENAME"
    fi

    # --- Custom rules directory ---
    if [ ! -d "$CUSTOM_RULES_PATH" ]; then
        echo "[MISSING] $CUSTOM_RULES_PATH → creating"
        mkdir -p $CUSTOM_RULES_PATH
    else
        echo "[OK] $CUSTOM_RULES_PATH exists"
    fi
    
    # --- dummy.conf file --- !!! Needed to not generate an error if the "custom_rules" folder is empty !!!
    if [ "$(find "$CUSTOM_RULES_PATH" -maxdepth 1 -type f | wc -l)" -eq 0 ]; then
        echo -e "#This is a dummy file necessary not to generate any warning with modsecurity trying to load configs at this path with no files at all.\n#If you created another .conf file at this path, you can delete this file." > $CUSTOM_RULES_PATH/dummy.conf
    fi

    # Check if the line exists, and if not, append it
    if ! grep -qF "Include $CUSTOM_RULES_PATH/*.conf" "$MODSEC_PATH/$MODSEC_RULES_FILENAME"; then
        echo -e "# Custom preprocessing user-defined rules\nInclude $CUSTOM_RULES_PATH/*.conf" >> "$MODSEC_PATH/$MODSEC_RULES_FILENAME"
    fi

    if ! grep -qF "Include $CRS_PATH/$CRS_SETUP_FILENAME" "$MODSEC_PATH/$MODSEC_RULES_FILENAME"; then
        echo -e "\n# OWASP-CRS default configuration\nInclude $CRS_PATH/$CRS_SETUP_FILENAME" >> "$MODSEC_PATH/$MODSEC_RULES_FILENAME"
    fi

    if ! grep -qF "Include $CRS_PATH/rules/*.conf" "$MODSEC_PATH/$MODSEC_RULES_FILENAME"; then
        echo -e "Include $CRS_PATH/rules/*.conf" >> "$MODSEC_PATH/$MODSEC_RULES_FILENAME"
    fi

    echo "=== Modsecurity + OWASP CRS deployed! ==="
fi