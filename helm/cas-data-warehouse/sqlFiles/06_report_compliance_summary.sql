drop materialized view if exists curated.report_compliance_summary;
create materialized view curated.report_compliance_summary as
(
    select 
        r.reporting_year_id as reporting_year,
		o.legal_name as operator_legal_name,
        op.name as operation_name,
		rcs.emissions_attributable_for_reporting,
		rcs.emissions_attributable_for_compliance,
		rcs.emissions_limit,
		rcs.excess_emissions,
		rcs.credited_emissions,
		rcs.reduction_factor,
		rcs.tightening_rate,
        rv.is_latest_submitted,
		rcs.id report_compliance_summary_id,
		rv.id as report_version_id,
		crv.id as compliance_report_version_id,
		op.id as operation_id,
		o.id as operator_id
		
    from erc.report_compliance_summary rcs
    join erc.report_version rv 
        on rcs.report_version_id = rv.id
    join erc.report r
        on rv.report_id = r.id
    join erc.operation op
        on r.operation_id = op.id
    join erc.operator o
        on r.operator_id = o.id
	join erc.compliance_report_version crv
		on rcs.id = crv.report_compliance_summary_id
);

create index report_comp_summary_report_comp_summary_id_fkey_idx on curated.report_compliance_summary (report_compliance_summary_id);
create index report_comp_summary_report_version_id_fkey_idx on curated.report_compliance_summary (report_version_id);
create index report_comp_summary_comp_report_version_id_fkey_idx on curated.report_compliance_summary (compliance_report_version_id);
create index report_comp_summary_operation_id_fkey_idx on curated.report_compliance_summary (operation_id);
create index report_comp_summary_operator_id_fkey_idx on curated.report_compliance_summary (operator_id);

comment on materialized view curated.report_compliance_summary is 'A curated materialized view of calculated compliance summary data in the obps database. Base table is erc.report_compliance_summary.';
