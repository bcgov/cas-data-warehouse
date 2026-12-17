drop materialized view if exists curated.report_methodology;
create materialized view curated.report_methodology as
(
    with x as(
        select 
                
                m.name,
                kv.key,
                kv.value, 
                rv.is_latest_submitted,
                rm.id as report_methodology_id,
                rm.report_emission_id,
                ra.facility_report_id,
                rm.report_version_id
                
            from erc.report_methodology rm
            join erc.methodology m
                on m.id = rm.methodology_id
            join erc.report_emission re
                on re.id = rm.report_emission_id
            join erc.report_source_type rst
                on rst.id = re.report_source_type_id
            join erc.report_activity ra
                on ra.id = rst.report_activity_id
            join erc.report_version rv
                on rv.id = rm.report_version_id,
            lateral jsonb_each_text(rm.json_data) AS kv
                where kv.key not like '%FieldUnits'
        ) 
    select 
        x.name, 
        x.key as methodology_name, 
        x.value, 
        rf.field_units, 
        x.is_latest_submitted, 
        x.report_methodology_id, 
        x.report_emission_id, 
        x.facility_report_id,
        x.report_version_id 
    from x 
    join erc.reporting_field rf on rf.slug = x.key
);

create index report_methodology_report_methodology_id_fkey_idx on curated.report_methodology (report_methodology_id);
create index report_methodology_report_emission_id_fkey_idx on curated.report_methodology (report_emission_id);
create index report_methodology_facility_report_id_fkey_idx on curated.report_methodology (facility_report_id);
create index report_methodology_report_version_id_fkey_idx on curated.report_methodology (report_version_id);

comment on materialized view curated.report_methodology is 'A curated materialized view of reported methodology data in the obps database. Base table is erc.report_methodology.';