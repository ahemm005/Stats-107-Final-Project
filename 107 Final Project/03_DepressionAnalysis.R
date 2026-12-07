# ==========================================
# 03_DepressionAnalysis.R
# Analysis of Median Household Income vs. Depression Prevalence
# ==========================================

# 1. Load required libraries
library(tidyverse)
library(ggplot2)

# 2. Load the clean dataset from 01_DataCleaning.R
new_data <- read.csv("cleaned_county_data.csv")

# 3. Filter dataset for specific disease (Depression)
depression_data <- new_data %>% 
  filter(MeasureId == "DEPRESSION")

view(depression_data)

# 4. Summary statistics for key variables

summary(depression_data$Data_Value)
# Data_Value represents the percentage of adults in the counties diagnosed with that disease
# which is about 23% on average

summary(depression_data$Median_Household_Income)
# Median_Household_income is $66,406 for all counties with depression prevalence which is the
#same across all health outcomes due to same counties

# Filter for counties with above average prevalence
depression_data$aboveavg <- ifelse (depression_data$Data_Value > 22.9, TRUE, FALSE)
mean(depression_data$Median_Household_Income[depression_data$aboveavg == TRUE], na.rm = TRUE)
# The average household income for households with above average depression prevalence is
# $63,380.11.


# Standard deviations
sd(depression_data$Median_Household_Income[depression_data$aboveavg == TRUE], na.rm = TRUE)
sd(depression_data$Data_Value, na.rm = TRUE)

# 5. Regression model
depression_data$Median_Household_Income = as.numeric(depression_data$Median_Household_Income)

summary(lm(Data_Value ~ Median_Household_Income, data = depression_data))
summary(lm(Data_Value ~ log(Median_Household_Income), data = depression_data))
summary(lm(Data_Value ~ I(Median_Household_Income^2), data = depression_data)) # highest R^2 and best CI
reg_model_dep <- lm(
  Data_Value ~ Median_Household_Income +
    I(Median_Household_Income^2),
  data = depression_data
  )
summary(reg_model_dep)
par(mfrow = c(2, 2)) #checking if regression model is valid using the 4 diagnostic plots
plot(reg_model_dep)
# Analysis of the 4 plots:  1: residuals (errors) are around 0 for the depression values, 2: the errors are normal (follow the line), 3: some heteroscedasticity detected..., 4: Outliers have low leverage (less than 0.1)
# Conclusion: Displaying a quadratic relationship for the relationship b/t depression and
# household income makes sense

# Check other regression models
summary(lm(Data_Value ~ Median_Household_Income, data = depression_data))
summary(lm(Data_Value ~ log(Median_Household_Income), data = depression_data))
summary(lm(log(Data_Value) ~ Median_Household_Income, data = depression_data))
summary(lm(log(Data_Value) ~ log(Median_Household_Income), data = depression_data))
summary(lm(Data_Value ~ Median_Household_Income + I(Median_Household_Income^2), data = depression_data))
summary(lm(Data_Value ~ I(Median_Household_Income^2), data = depression_data)) # most significant
#pure quadratic regression model is the most significant


# 6. Initial regression plot
ggplot(depression_data, aes(x = Median_Household_Income, y = Data_Value)) +
  geom_point(alpha = 0.3, color = "forestgreen") +
  geom_smooth(method = "lm", formula = y ~ I(x^2), color = "darkred", se = TRUE) +
  labs(
    title = "County Median Household Income vs. Depression Prevalence",
    subtitle = "CDC Health & Census Income Data",
    x = "Median Household Income ($)",
    y = "Depression Prevalence (%)"
  )
# This regression plot shows simplified code of the finalized visualization used in our report! 

#7. Final Depression regression plot w/ Visualization Sync

depression_plot <- new_data %>% 
  mutate(Median_Household_Income = as.numeric(as.character(Median_Household_Income))) %>%
  filter(MeasureId == "DEPRESSION") %>% 
  ggplot(aes(x = Median_Household_Income, y = Data_Value)) + 
  geom_point(alpha = 0.5, color = "darkorchid") + 
  geom_smooth(
    method = "lm",
    formula = y ~ I(x^2),
    color = "darkred",
    se = TRUE
  ) +
  theme_minimal() + 
  labs( 
    title = "Depression Prevalence vs. Median Household Income", 
    subtitle = "CDC PLACES & US Census ACS Data",
    x = "Median Household Income ($)", 
    y = "Depression Prevalence (%)" 
  )

print(depression_plot)

# 8. Correlation between arthritis and depression
summary(lm(depression_data$Data_Value ~ depression_data$Median_Household_Income + arthritis_data$Data_Value))
#increases r^2 by 11% to add arthritis; causal effect not studied, but both health statuses seem to have a correlation!
summary(lm(arthritis_data$Data_Value ~ depression_data$Data_Value))
#16% r^2 for both
plot(depression_data$Data_Value ~ arthritis_data$Data_Value, main = "Depression v Arthritis prevalence", xlab = "Arthritis Prevalence (%)", ylab = "Depression Prevalence (%)")
#positive correlation shown!

#9. Depression Per region

depression_region_summary <- depression_data %>%
  group_by(Region) %>%
  summarise(
    number_of_counties = n(),
    mean_depression = mean(Data_Value, na.rm = TRUE),
    median_depression = median(Data_Value, na.rm = TRUE),
    mean_income = mean(Median_Household_Income, na.rm = TRUE),
    median_income = median(Median_Household_Income, na.rm = TRUE)
  )
depression_region_summary
# Highest median depression prevalence: South (lowest median income)
# Lowest median depression prevalence: Northeast (highest median income)

ggplot(depression_data, aes( x = Median_Household_Income, y = Data_Value, color = Region)) + 
  geom_point(alpha = 0.3) +
  geom_smooth(method = "lm", formula =  y ~ I(x^2), color = "darkred", se = TRUE) +
  facet_wrap(~ Region) +
  labs(
    title = " Median Household Income vs. Depression Prevalence by Census Region",
    subtitle = "CDC PLACES & US Census ACS Data",
    x = "Median Household Income ($)",
    y = "Depression Prevalence (%)"
  )
