drop materialized view if exists curated.report_fuel;
create materialized view curated.report_fuel as
(
    select 
        r.reporting_year_id as reporting_year,
        o.legal_name as operator_legal_name,
        op.name as operation_name,
        fr.facility_name,
        fr.facility_type,
        a.name as activity,
        st.name as source_type,
        ft.name as fuel_type,
        ft.unit as fuel_unit,
        ft.classification as fuel_classification,
        (rf.json_data ->> 'annualFuelAmount')::numeric as annual_fuel_amount,
        rv.is_latest_submitted,
        rf.id as report_fuel_id,
		rv.id as report_version_id,
		fr.facility_id as facility_id,
		op.id as operation_id,
		o.id as operator_id
    from erc.report_fuel rf
    join erc.fuel_type ft
        on rf.fuel_type_id = ft.id
    join erc.report_source_type rst
        on rf.report_source_type_id = rst.id
    join erc.source_type st
        on rst.source_type_id = st.id
    join erc.report_activity ra
        on rst.report_activity_id = ra.id
    join erc.activity a
        on ra.activity_id = a.id
    join erc.facility_report fr
        on ra.facility_report_id = fr.id
    join erc.report_version rv 
        on fr.report_version_id = rv.id
    join erc.report r
        on rv.report_id = r.id
    join erc.operation op
        on r.operation_id = op.id
    join erc.operator o
        on r.operator_id = o.id
);

create index report_fuel_report_fuel_id_fkey_idx on curated.report_emisison (report_fuel_id)
create index report_fuel_report_version_id_fkey_idx on curated.report_emisison (report_version_id)
create index report_fuel_facility_id_fkey_idx on curated.report_emisison (facility_id)
create index report_fuel_operation_id_fkey_idx on curated.report_emisison (operation_id)
create index report_fuel_operator_id_fkey_idx on curated.report_emisison (operator_id)

comment on materialized_view curated.report_emission is 'A curated materialized view of reported fuel data in the obps database. Base table is erc.report_fuel.'