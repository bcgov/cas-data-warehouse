drop materialized view if exists curated.report_production_allocation;
create materialized view curated.report_production_allocation as
(
    select 
        r.reporting_year_id as reporting_year,
        o.legal_name as operator_legal_name,
        op.name as operation_name,
        p.name as product_name,
        p.unit as product_unit,
        p.is_regulated,
        ec.category_name as emission_category,
        rpea.allocated_quantity as tco2e_allocated_to_product,
        rv.is_latest_submitted,
        rpea.id as report_product_emission_allocation_id,
        rp.facility_report_id,
        rv.id as report_version_id,
        p.id as product_id,
		op.id as operation_id,
		o.id as operator_id
    from erc.report_product_emission_allocation rpea
    join erc.report_product rp
        on rpea.report_product_id = rp.id
    join erc.regulated_product p
        on rp.product_id = p.id
    join erc.emission_category ec
        on rpea.emission_category_id = ec.id
    join erc.report_version rv 
        on rpea.report_version_id = rv.id
    join erc.report r
        on rv.report_id = r.id
    join erc.operation op
        on r.operation_id = op.id
    join erc.operator o
        on r.operator_id = o.id
);

create index report_prod_alloc_report_prod_alloc_id_fkey_idx on curated.report_production_allocation (report_product_emission_allocation_id);
create index report_prod_alloc_facility_report_id_fkey_idx on curated.report_production_allocation (facility_report_id);
create index report_prod_alloc_report_version_id_fkey_idx on curated.report_production_allocation (report_version_id);
create index report_prod_alloc_product_id_fkey_idx on curated.report_production_allocation (product_id);
create index report_prod_alloc_operation_id_fkey_idx on curated.report_production_allocation (operation_id);
create index report_prod_alloc_operator_id_fkey_idx on curated.report_production_allocation (operator_id);

comment on materialized view curated.report_production_allocation is 'A curated materialized view of reported product-emission allocation data in the obps database. Base table is erc.report_product_emission_allocation.';