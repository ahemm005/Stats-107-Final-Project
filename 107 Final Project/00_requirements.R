## Add all libraries that we need to run code

if (!require(tidyverse)) {       
  install.packages("tidyverse") 
  library(tidyverse)            
}
if (!require(magrittr)) {       
  install.packages("dplyr") 
  library(dplyr)          
}
if (!require(magrittr)) {       
  install.packages("ggplot2") 
  library(ggplot2)          
}
