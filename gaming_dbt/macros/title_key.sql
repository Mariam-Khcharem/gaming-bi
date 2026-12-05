-- ============================================================
-- title_key : clé de titre normalisée, partagée par les 4 sources
-- But : faire correspondre "Battlefield™ 2042" (Steam) et
--       "Battlefield 2042" (Twitch, Metacritic, VGChartz).
-- Étapes : minuscules -> accents retirés -> on garde lettres et chiffres
-- Exemple : "Sid Meier’s Civilization® VI" -> "sidmeierscivilizationvi"
-- ============================================================
{% macro title_key(colonne) -%}
    nullif(
        regexp_replace(
            translate(
                lower({{ colonne }}),
                'áàâäãåéèêëíìîïóòôöõúùûüçñýÿ',
                'aaaaaaeeeeiiiiooooouuuucnyy'
            ),
            '[^a-z0-9]', '', 'g'
        ),
        ''
    )
{%- endmacro %}
