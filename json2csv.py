import json
import csv

# Function to convert JSON to CSV
def json_to_csv(json_filepath, csv_filepath):
    # Open the JSON file for reading
    with open(json_filepath, 'r') as json_file:
        # Load the JSON content
        data = json.load(json_file)

        # Open the CSV file for writing
        with open(csv_filepath, 'w', newline='') as csv_file:
            # Create a CSV writer object
            csv_writer = csv.writer(csv_file)

            # Extract headers from the first JSON object (assuming all objects have the same keys)
            headers = data[0].keys()

            # Write the headers to the CSV file
            csv_writer.writerow(headers)

            # Write the JSON objects to the CSV file
            for item in data:
                csv_writer.writerow(item.values())

# Example usage
json_filepath = 'results\\MidjourneyT2I\\news_MidjourneyT2I_4f_GRBG.json'
out = json_filepath.split(".")[0] + ".csv"
json_to_csv(json_filepath, out)

print(f"JSON data from '{json_filepath}' has been successfully converted to CSV format in '{out}'.")