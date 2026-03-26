# Access and Support to Education and Training Survey (ASETS)
# "Most recent employment" (EM) module
# Converted from survey specification to QML format

qmlVersion: "1.0"

questionnaire:
  title: "ASETS - Most Recent Employment"
  codeInit: |
    # Track whether respondent worked at a job/business during the reference period
    worked_jb = False
    # Track employment type from Q7
    is_employee = False
    is_self_employed = False
    is_family_business = False
    # Track number of employees at location for C24 condition
    location_size = 0

  blocks:
    # Block 1: Initial Activity Classification
    - id: b_activity
      title: "Main Activity"
      items:
        - id: q2_main_activity
          kind: Question
          title: "During the reference period, what was your main activity?"
          input:
            control: Radio
            labels:
              1: "Working at a job or business"
              2: "Doing volunteer work"
              3: "Looking for work"
              4: "Going to school"
              5: "Taking care of family or household responsibilities"
              6: "Retired"
              7: "Long term illness or disability"
              8: "Other"
          codeBlock: |
            if q2_main_activity.outcome == 1:
                worked_jb = True

        - id: q3_worked_jb
          kind: Question
          title: "Did you work at a job or business at any time during the reference period?"
          precondition:
            - predicate: q2_main_activity.outcome != 1
          input:
            control: Switch
            off: "No"
            on: "Yes"
          codeBlock: |
            if q3_worked_jb.outcome == 1:
                worked_jb = True

        # Note: If Q3 = No, respondent leaves the survey
        # In QML, subsequent questions have preconditions requiring worked_jb = True

    # Block 2: Self-Employment Status
    - id: b_self_employment
      title: "Self-Employment Status"
      items:
        - id: q4_self_employed
          kind: Question
          title: "During the reference period, were you self-employed at any time?"
          precondition:
            - predicate: worked_jb == True
          input:
            control: Switch
            off: "No"
            on: "Yes"

        - id: q5_multiple_jobs
          kind: Question
          title: "Did you work at more than one job or business during the reference period?"
          precondition:
            - predicate: worked_jb == True
          input:
            control: Switch
            off: "No"
            on: "Yes"

        - id: q6_job_count
          kind: Question
          title: "How many jobs or businesses did you have during the reference period?"
          precondition:
            - predicate: q5_multiple_jobs.outcome == 1
          input:
            control: Editbox
            min: 2
            max: 10
            right: "jobs/businesses"

    # Block 3: Most Recent Job Classification
    - id: b_job_classification
      title: "Most Recent Job Classification"
      items:
        # C7: Routing condition - self-employed with only one job go directly to Q8
        # Others see the preparation text and Q7

        - id: r7_intro
          kind: Comment
          title: "The following questions are about the most recent job or business you worked at during the reference period."
          precondition:
            # Show if NOT (self-employed AND single job)
            - predicate: worked_jb == True
            - predicate: q4_self_employed.outcome == 0 or q5_multiple_jobs.outcome == 1

        - id: q7_employment_type
          kind: Question
          title: "In your most recent job or business, were you:"
          precondition:
            # Show if NOT (self-employed AND single job)
            - predicate: worked_jb == True
            - predicate: q4_self_employed.outcome == 0 or q5_multiple_jobs.outcome == 1
          input:
            control: Radio
            labels:
              1: "An employee"
              2: "Self-employed"
              3: "Working in a family business without pay"
          codeBlock: |
            is_employee = q7_employment_type.outcome == 1
            is_self_employed = q7_employment_type.outcome == 2
            is_family_business = q7_employment_type.outcome == 3

    # Block 4: Self-Employment Details (for self-employed respondents)
    - id: b_self_employment_details
      title: "Self-Employment Details"
      items:
        - id: q8_has_employees
          kind: Question
          title: "Did you have any employees?"
          precondition:
            - predicate: worked_jb == True
            # Asked if: (Q4=yes AND Q5=no) OR Q7=self-employed
            - predicate: (q4_self_employed.outcome == 1 and q5_multiple_jobs.outcome == 0) or is_self_employed == True
          input:
            control: Switch
            off: "No"
            on: "Yes"

        - id: q9_employee_count
          kind: Question
          title: "On average, how many employees did you have during the reference period?"
          precondition:
            - predicate: q8_has_employees.outcome == 1
          input:
            control: Editbox
            min: 1
            max: 10000
            right: "employees"

        - id: q10a_business_name
          kind: Comment
          title: "Please provide the name of your business (recorded for internal reference)."
          precondition:
            - predicate: worked_jb == True
            # For all self-employed: (Q4=yes AND Q5=no) OR Q7=self-employed
            - predicate: (q4_self_employed.outcome == 1 and q5_multiple_jobs.outcome == 0) or is_self_employed == True

    # Block 5: Employer Details (for employees and family business workers)
    - id: b_employer_details
      title: "Employer Details"
      items:
        - id: q10b_employer_name
          kind: Comment
          title: "Please provide the name of your most recent employer or family business (recorded for internal reference)."
          precondition:
            - predicate: worked_jb == True
            # For employees (Q7=1) or family business (Q7=3)
            - predicate: is_employee == True or is_family_business == True

    # Block 6: Job Details (for all respondents)
    - id: b_job_details
      title: "Job Details"
      items:
        - id: q11_industry
          kind: Question
          title: "What kind of business, industry, or service was this?"
          precondition:
            - predicate: worked_jb == True
          input:
            control: Dropdown
            labels:
              1: "Agriculture, Forestry, Fishing and Hunting"
              2: "Mining, Quarrying, and Oil and Gas Extraction"
              3: "Utilities"
              4: "Construction"
              5: "Manufacturing"
              6: "Wholesale Trade"
              7: "Retail Trade"
              8: "Transportation and Warehousing"
              9: "Information"
              10: "Finance and Insurance"
              11: "Real Estate and Rental and Leasing"
              12: "Professional, Scientific, and Technical Services"
              13: "Management of Companies and Enterprises"
              14: "Administrative and Support Services"
              15: "Educational Services"
              16: "Health Care and Social Assistance"
              17: "Arts, Entertainment, and Recreation"
              18: "Accommodation and Food Services"
              19: "Public Administration"
              20: "Other Services"

        - id: q12_work_type
          kind: Question
          title: "What kind of work were you doing?"
          precondition:
            - predicate: worked_jb == True
          input:
            control: Dropdown
            labels:
              1: "Management"
              2: "Business and Financial Operations"
              3: "Computer and Mathematical"
              4: "Architecture and Engineering"
              5: "Life, Physical, and Social Science"
              6: "Community and Social Service"
              7: "Legal"
              8: "Educational Instruction and Library"
              9: "Arts, Design, Entertainment, Sports, and Media"
              10: "Healthcare Practitioners and Technical"
              11: "Healthcare Support"
              12: "Protective Service"
              13: "Food Preparation and Serving"
              14: "Building and Grounds Cleaning and Maintenance"
              15: "Personal Care and Service"
              16: "Sales and Related"
              17: "Office and Administrative Support"
              18: "Farming, Fishing, and Forestry"
              19: "Construction and Extraction"
              20: "Installation, Maintenance, and Repair"
              21: "Production"
              22: "Transportation and Material Moving"
              23: "Other"

        - id: q13_duties
          kind: Question
          title: "What were your most important activities or duties?"
          precondition:
            - predicate: worked_jb == True
          input:
            control: Dropdown
            labels:
              1: "Supervising or managing others"
              2: "Analyzing data or information"
              3: "Customer service or client interaction"
              4: "Physical labor or manual work"
              5: "Administrative or clerical tasks"
              6: "Technical or specialized tasks"
              7: "Teaching or training"
              8: "Creative or design work"
              9: "Sales or marketing"
              10: "Other"

        - id: q14_start_year
          kind: Question
          title: "When did you start working at this job or business?"
          precondition:
            - predicate: worked_jb == True
          input:
            control: Editbox
            min: 1950
            max: 2025
            left: "Year:"
          postcondition:
            - predicate: q14_start_year.outcome <= 2025
              hint: "Start year cannot be in the future"

    # Block 7: Employee Working Conditions (for employees only)
    - id: b_employee_conditions
      title: "Working Conditions"
      items:
        # C18: Self-employed and family business skip to Q25
        # Employees continue with Q18-Q24

        - id: q18_union_member
          kind: Question
          title: "In this job, were you a union member?"
          precondition:
            - predicate: is_employee == True
          input:
            control: Switch
            off: "No"
            on: "Yes"

        - id: q19_union_covered
          kind: Question
          title: "Were you covered by a union contract or collective agreement?"
          precondition:
            - predicate: is_employee == True
            - predicate: q18_union_member.outcome == 0
          input:
            control: Switch
            off: "No"
            on: "Yes"

        - id: q20_job_permanence
          kind: Question
          title: "Was this job permanent, or was there some way that it was not permanent?"
          precondition:
            - predicate: is_employee == True
          input:
            control: Radio
            labels:
              1: "Permanent"
              2: "Not permanent"

        - id: q21_non_permanent_type
          kind: Question
          title: "In what way was this job not permanent?"
          precondition:
            - predicate: is_employee == True
            - predicate: q20_job_permanence.outcome == 2
          input:
            control: Radio
            labels:
              1: "Seasonal job"
              2: "Temporary, term, or contract job (non-seasonal)"
              3: "Casual job"
              4: "Other"

        - id: q22_location_size
          kind: Question
          title: "About how many persons were employed at the location where you worked?"
          precondition:
            - predicate: is_employee == True
          input:
            control: Radio
            labels:
              1: "Less than 20"
              2: "20 to 99"
              3: "100 to 499"
              4: "500 or more"
          codeBlock: |
            # Store location size for C24 condition
            # Using midpoint approximations: 1=10, 2=60, 3=300, 4=500
            if q22_location_size.outcome == 1:
                location_size = 10
            if q22_location_size.outcome == 2:
                location_size = 60
            if q22_location_size.outcome == 3:
                location_size = 300
            if q22_location_size.outcome == 4:
                location_size = 500

        - id: q23_multiple_locations
          kind: Question
          title: "Did your employer operate at more than one location?"
          precondition:
            - predicate: is_employee == True
          input:
            control: Switch
            off: "No"
            on: "Yes"

        # C24: If multiple locations AND location size < 500, ask Q24
        - id: q24_total_employees
          kind: Question
          title: "In total, about how many persons were employed at all locations?"
          precondition:
            - predicate: is_employee == True
            - predicate: q23_multiple_locations.outcome == 1
            - predicate: location_size < 500
          input:
            control: Radio
            labels:
              1: "Less than 20"
              2: "20 to 99"
              3: "100 to 499"
              4: "500 or more"

    # Block 8: Hours Worked (for all respondents)
    - id: b_hours
      title: "Hours Worked"
      items:
        - id: q25_weekly_hours
          kind: Question
          title: "How many paid hours did you usually work per week at this job or business?"
          precondition:
            - predicate: worked_jb == True
          input:
            control: Editbox
            min: 0
            max: 80
            right: "hours per week"
          postcondition:
            - predicate: q25_weekly_hours.outcome >= 0
              hint: "Hours cannot be negative"
            - predicate: q25_weekly_hours.outcome <= 80
              hint: "Weekly hours seem unusually high"

        - id: survey_complete
          kind: Comment
          title: "Thank you for completing the employment section of the survey."
          precondition:
            - predicate: worked_jb == True
