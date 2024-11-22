import csv
from PIL import Image

with open('corrupted_MidjourneyT2I_news.csv', 'r') as file:
    csv_reader = csv.reader(file)
    for row in csv_reader:
        print(row)
        if row[1] == '.jpg':
            img = Image.open(row[0])
            img.save(row[0], 'JPEG')

# Replace with the path to your MATLAB executable
# matlab_path = "C:\\Program Files\\MATLAB\\R2024b\\bin\\matlab.exe"
# script_path = "C:\\Users\\user\Documents\\GitHub\\CFAv2\\FindCorruptedImages.m"

# print(f'\"{matlab_path}\" -nodisplay -nosplash -nodesktop -r  \"run(\'{script_path}\');exit;\"')
# # Run the MATLAB script
# os.system(f'\"{matlab_path}\" -nodisplay -nosplash -nodesktop -r  \"run(\'{script_path}\');exit;\"')

# Open the WebP image
# img = Image.open("C:\\Users\\user\\Desktop\\ARIA_Dataset\\Midjourney\\T2I\\news\\59c870c9-9d76-5e43-8d22-2fa32fe6d90d.jpg")

# img.save('C:\\Users\\user\\Desktop\\ARIA_Dataset\\Midjourney\\T2I\\news\\59c870c9-9d76-5e43-8d22-2fa32fe6d90d.jpg', 'JPEG')