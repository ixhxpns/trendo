# Fashion app - recommendation system

! Do not push your python env to the repo
add necessary folder to gitignore if it needed

## structure of the project
* investigation folder - jupyter notebooks, investigation files
* server_app - fast api
* streamlit_app - demo app for recommendation system investigation

## structure of endpoints
* **IMPORTANT - do not run the endpoint /data_parsing, /data_analysation, /vectorization  if you do not how it works etc.**
* /data_parsing - endpoint for data parsing information from instagram and save data to json
* /data_analysation - endpoint for data analysation with using openAI vision, use like input the output from the previous endpoint
* /vectorization - endpoint for data vectorization with using embedded models, use like input the output from the previous endpoint
* /recommendation - endpoint for streamlit (visualization of recommendation system)
* /recommendation/v2 - endpoint for main recommendation system that will be used by main server
* /clothes_recognition - endpoint for the main server for clothes description by url

## Run the project (backend)
* in folder server_app create .env file 
* add variables (your values) like in .env.example file
* cd server_app
* in folder cd server_app create venv for your project
* install all necessary libs - pip install -r requirements.txt
* run the project: uvicorn main:app --host 127.0.0.1 --port 8000 --reload
* open http://localhost:8000/docs - enjoy
* use POST /recommendations/v2 for testing via endpoint

## Run the project (UI)
* in folder cd streamlit create venv for your project
* install all necessary libs - pip install -r requirements.txt
* run the project: streamlit run main.py