-- ============================================================
-- generate_schema_name : utilise le nom de schéma tel quel
-- Par défaut, dbt colle le schéma du profil devant : "public_silver".
-- Avec cette macro, les modèles vont directement dans "silver" et "gold".
-- ============================================================
{% macro generate_schema_name(custom_schema_name, node) -%}
    {%- if custom_schema_name is none -%}
        {{ target.schema }}
    {%- else -%}
        {{ custom_schema_name | trim }}
    {%- endif -%}
{%- endmacro %}
