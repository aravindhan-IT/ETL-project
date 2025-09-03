-- find top 10 highest reveue generating products
select top 10 sub_category,sum(profit) as tol from df_orders
group by sub_category
order by tol desc 
;

