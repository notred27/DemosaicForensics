import json
import csv
from os import listdir
from os.path import isfile, join

# Function to convert JSON to CSV
def json_to_csv(json_dir, csv_filepath):

    # Open the CSV file for writing
    with open(csv_filepath, 'w', newline='') as csv_file:
        # Create a CSV writer object
        csv_writer = csv.writer(csv_file)

        # Open the JSON file for reading
        for file in [f for f in listdir(json_dir) if isfile(join(json_dir, f))]:
            with open(json_dir + "\\" + file, 'r') as json_file:
                    # Load the JSON content
                data = json.load(json_file)
                # Extract headers from the first JSON object (assuming all objects have the same keys)
                headers = data[0].keys()

                # Write the headers to the CSV file
                csv_writer.writerow(headers)

                # Write the JSON objects to the CSV file
                for item in data:
                    csv_writer.writerow(item.values())





json_dir = "results\\StarryAI\\T2I"
out_path = "results\\StarryAI\\T2I_all_4f_GRBG.csv"
print(out_path)


json_to_csv(json_dir, out_path)

print(f"JSON data from '{json_dir}' has been successfully converted to CSV format in '{out_path}'.")

