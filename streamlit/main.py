import streamlit as st
import requests
import json

from clothes import arr_clothes

if "clothes_list" not in st.session_state:
    st.session_state.clothes_list = arr_clothes[0]
    
def select_clothes_box():
    st.session_state.clothes_list = arr_clothes[int(st.session_state.selected_clothes_position) - 1]



# FastAPI backend URL
API_URL = "http://localhost:8000/recommendations/"

# Streamlit UI
st.set_page_config(layout="wide")  # Full-screen layout
st.title("Fashion Outfit Recommendation")

# Layout with two columns
col1, col2 = st.columns([2, 2])

with col1:
    st.subheader("Enter Details")
    clothes_options = st.selectbox("Option", ["1", "2", "3", "4", "5"], key="selected_clothes_position", on_change=select_clothes_box)
    clothes = st.text_area("Clothes List", placeholder="Enter available clothing items", value=st.session_state.clothes_list, height=300)
    
    events_list = ["Black Tie", "White Tie", "Business Formal", "Business Casual", 
            "Cocktail Party", "Casual Outings", "Smart Casual", "Beach Party / Vacation", 
            "Hiking / Adventure", "Gym / Yoga", "Traditional Ceremonies / Weddings", 
            "Religious Gatherings", "Costume Party", "Music Festivals"]
    event =  st.selectbox("Option", events_list, key="event_key", on_change=select_clothes_box)
    sex = st.selectbox("Sex", ["woman", "man"])
    
    if st.button("Generate Outfit Recommendation"):
        with st.spinner("Fetching recommendation..."):
            payload = {"clothes": clothes, "event": event, "sex": sex}
            response = requests.post(API_URL, json=payload)
            
            if response.status_code == 200:
                print(response.json().get("message", "No response"))
                st.session_state["recommendation"] = response.json().get("message", "No response")
                st.session_state["recommendation"] = json.loads(st.session_state["recommendation"])
            else:
                st.error("Failed to get recommendation. Please try again.")

with col2:
    st.subheader("Recommended Outfit")
    if "recommendation" in st.session_state:
        st.write("Headwear: ")
        st.write(st.session_state["recommendation"]['headwear'])
        
        st.write("Top: ")
        st.write(st.session_state["recommendation"]['top'])
        
        st.write("Outer layer: ")
        st.write(st.session_state["recommendation"]['outer_layer'])
        
        st.write("Bottom: ")
        st.write(st.session_state["recommendation"]['bottom'])
        
        st.write("Footwear: ")
        st.write(st.session_state["recommendation"]['footwear'])
        
        
    else:
        st.info("No recommendation yet. Enter details in the left panel and submit.")
