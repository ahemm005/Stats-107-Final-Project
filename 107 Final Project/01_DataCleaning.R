## Call, Merge, and Clean Data

mhi = read.csv("../ACSDT5Y2023.B19013-Data.csv") 
## median household income by county data
mhi = mhi[-1, ]
#Remove sentences in raw data
mhi <- mhi %>%
  rename(
    Median_Household_Income = B19013_001E,
    Income_MOE = B19013_001M
  )
## rename columns in raw data set for better readability

dp = read.csv("../PLACES__Local_Data_for_Better_Health,_County_Data,_2025_release_20261102.csv",
              stringsAsFactors = FALSE,
              colClasses = c(LocationID = "character"))

## disease percentage by county data
dp = dp %>% filter(DataValueTypeID == "CrdPrv")
#stops duplication

mhi$FIPS = substr(mhi$GEO_ID, nchar(mhi$GEO_ID) - 4 ,nchar(mhi$GEO_ID))
dp$FIPS = str_pad(dp$LocationID, width = 5, side = "left", pad = "0")
# clean each data set and have a similar row of FIP codes
# the raw data set (PLACES__Local_Data_for_Better_Health,_County_Data,_2025_release_20261102.csv) is missing leading 0's with LocationID (FIPS code)
# (example: 6 instead of 06 for California)

comp_data = merge(mhi, dp, by = "FIPS")
#combine the two datasets into a single dataset to make comparisons easier
comp_data$Median_Household_Income <- as.numeric(comp_data$Median_Household_Income)
comp_data$TotalPopulation <- as.numeric(gsub(",", "", comp_data$TotalPopulation))
# convert necessary variables (Median_Household_Income, TotalPopulation) to numeric values
# removes commas from TotalPopulation

# Adding "Region" Column suggestion from prof. (Northeast, Midwest, South, and West)
comp_data = comp_data %>%
  mutate(
    state_fips = substr(FIPS, 1, 2),
    Region = case_when (
      state_fips %in% c("09", "23", "25", "33", "34", "36", "42", "44", "50") ~ "Northeast", 
      state_fips %in% c("17", "18", "19", "20", "26", "27", "29", "31", "38", "39", "46", "55") ~ "Midwest", 
      state_fips %in% c("01", "05", "10", "11", "12", "13", "21", "22", "24", "28", "37", "40", "45", "47", "48", "51", "54") ~ "South", 
      state_fips %in% c("02", "04", "06", "08", "15", "16", "30", "32", "35", "41", "49", "53", "56") ~ "West"
    )
  ) %>%
  select(
    FIPS,
    NAME,
    Median_Household_Income,
    Year,
    Measure,
    MeasureId,
    Data_Value,
    TotalPopulation,
    Region
  )
write.csv(comp_data, "cleaned_county_data.csv", row.names = FALSE)
#clean comparison data to the columns we need
