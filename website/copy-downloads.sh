set -eu

rm -f docs/search.json
mkdir -p docs/data/nhanes_99_02
cp ../report.html ../report.pdf ../data_management.pdf docs/
cp ../data/*.[xX][pP][tT] ../data/*_PUBLIC.dat docs/data/
cp ../data/nhanes_99_02/*.xpt ../data/nhanes_99_02/*_PUBLIC.dat \
  ../data/nhanes_99_02/dnmepi.sas7bdat docs/data/nhanes_99_02/
