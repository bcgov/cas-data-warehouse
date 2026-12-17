drop materialized view if exists curated.report_emission;
create materialized view curated.report_emission as
(
    select 
        r.reporting_year_id as reporting_year,
        o.legal_name as operator_legal_name,
        op.name as operation_name,
        fr.facility_name,
        fr.facility_type,
        a.name as activity,
        st.name as source_type,
		gt.chemical_formula,
        (re.json_data ->> 'equivalentEmission')::numeric as tCO2e,
        rv.is_latest_submitted,
        re.id as report_emission_id,
		rv.id as report_version_id,
		fr.facility_id as facility_id,
		op.id as operation_id,
		o.id as operator_id
		
    from erc.report_emission re
    join erc.report_source_type rst
        on re.report_source_type_id = rst.id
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
	join erc.gas_type gt
		on re.gas_type_id = gt.id
);

create index report_emission_report_emission_id_fkey_idx on curated.report_emission (report_emission_id);
create index report_emission_report_version_id_fkey_idx on curated.report_emission (report_version_id);
create index report_emission_facility_id_fkey_idx on curated.report_emission (facility_id);
create index report_emission_operation_id_fkey_idx on curated.report_emission (operation_id);
create index report_emission_operator_id_fkey_idx on curated.report_emission (operator_id);

comment on materialized view curated.report_emission is 'A curated materialized view of reported emission data in the obps database. Raw base table is erc.report_emission.';