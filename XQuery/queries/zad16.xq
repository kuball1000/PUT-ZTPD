let $years := doc("db/bib/bib.xml")/bib/book/@year
return <przedział>{min($years)} - {max($years)}</przedział>
