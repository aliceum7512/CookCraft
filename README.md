# HZ_CookCraft-Duo_atu2_lnp35

## Demo 1 Script
To introduce our project, our goal is to create a mobile application that uses computer vision, NLP, and external API's to generate customized recipe generation and recommendations based on what is already in your fridge and/or what you buy from the grocery store. 

For our demo, we will be showcasing the backend and frontend components of our code separately.

For backend showcase, Alice will show the results of our YOLOV5 trained model and its current accuracy on the validation data set. Then we will also showcase the terminal interactions for the steps that will be taken to recieve input and generate outputs. The YoloV5 Model that was trained and validated on 200 images will be tested against 22 images of each ingredient. She will also be testing that basic recipe reconmendation system is able to pull recipe instructions with basic ingredients inputs (ex. chicken, apples, onion, garlic, spinach, oil, cornstarch, broccoli, milk, butter, flour)

For frontend showcase, Lily will showcase the application running on a physical mobile iPhone and our current pages that can be navigated. We will also demo our current frontend code attempting the API calls for image processing such as upload and retrieve images via the XCode output. This front end code will be tested against integration testing based on outputs from XCode terminal.

## Commands for Running Code

### Backend:
- 'cd' into main directory of project
- create venv 'python3 -m venv venv' (Ensure you are using python 3.9 to 3.12 with python3 --version)
- activate venv 'source venv/bin/activate'
- run 'pip install -r requirements.txt'

### Training and Testing YOLOv5 Model

- 'cd' into 'cv' folder
- run 'pip3.11 install -r requirements.txt' -> specific torch version requires pip3.11

#### Training: 
- run 'python3 train.py --img 640 --batch 16 --epochs 50 --data data.yaml --weights yolov5s.pt --cache' (~1.5 hours)
#### Testing: 
- run 'python3 train.py --img 640 --batch 16 --epochs 50 --data data.yaml --weights yolov5s.pt --cache'
#### Evaluating: 
- run 'python3 detect.py --weights runs/train/exp/weights/best.pt --source ./datasets/tests/test2.jpg' (or whatever image you want to try)
#### Detection File:
- run 'main.py' to get .txt file with identified grocery objects

### Recipe Interaction System on Terminal
- 'cd' into the main folder for the project
- run 'python3 main.py'
- write into terminal list of ingredients (for demo, use this: chicken, apples, onion, garlic, spinach, oil, cornstarch, broccoli, milk, butter, flour)
- enter which recipes you liked from the available recipes that were given based on ingredients inputted
- enter specific search query for what kind of recipes you want
- final ranked recipes will be outputted with scores for each recommendation system approach

### Frontend
- (Optional) Have an iPhone with developer tools enabled
- Install XCode tools
- cd into CookCraft Folder
- open CookCraft.xcodeproj
- run as any iOS simulator, or optionally iPhone with usb connected to laptop

### Tests
- 'cd' into main folder for the project
- run 'pytest test.py': 9 test cases should pass
