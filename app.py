
import streamlit as st
import pandas as pd
from db_connection import create_connection

st.set_page_config(
    page_title="FoodBridge",
    page_icon="🍲",
    layout="wide"
)

st.title("FoodBridge")
st.subheader("Connecting Surplus Food with People in Need")

st.write("Helping restaurants share surplus food with NGOs and reduce food waste.")

menu = st.sidebar.selectbox(
    "Menu",
    ["Dashboard", "Add Surplus Food", "View Available Food",
     "Request Food", "View Donations"]
)

connection = create_connection()

if connection:

    cursor = connection.cursor()

    if menu == "Dashboard":

        st.header("Dashboard")

        cursor.execute("SELECT COUNT(*) FROM food_listings")
        total_food = cursor.fetchone()[0]

        cursor.execute("SELECT COUNT(*) FROM donations")
        total_donations = cursor.fetchone()[0]

        cursor.execute(
            "SELECT COUNT(*) FROM food_listings WHERE status = 'Available'"
        )
        available_food = cursor.fetchone()[0]

        col1, col2, col3 = st.columns(3)

        col1.metric("Total Food Listings", total_food)
        col2.metric("Total Donations", total_donations)
        col3.metric("Available Food", available_food)

    elif menu == "Add Surplus Food":

        st.header("Add Surplus Food")

        cursor.execute(
            "SELECT restaurant_id, restaurant_name FROM restaurants"
        )

        restaurants = cursor.fetchall()

        restaurant_options = {
            name: restaurant_id for restaurant_id, name in restaurants
        }

        with st.form("food_form"):

            restaurant_name = st.selectbox(
                "Select Restaurant", list(restaurant_options.keys())
            )

            food_name = st.text_input("Food Name")
            quantity = st.number_input("Quantity", min_value=1, step=1)
            expiry_date = st.date_input("Expiry Date")
            expiry_time = st.time_input("Expiry Time")

            submit = st.form_submit_button("Add Food")

            if submit:
                if food_name.strip():

                    expiry = f"{expiry_date} {expiry_time}"

                    cursor.execute(
                        """
                        INSERT INTO food_listings
                        (restaurant_id, food_name, quantity, expiry_time, status)
                        VALUES (%s, %s, %s, %s, 'Available')
                        """,
                        (
                            restaurant_options[restaurant_name],
                            food_name.strip(),
                            quantity,
                            expiry
                        )
                    )

                    connection.commit()
                    st.success("Food added successfully!")

                else:
                    st.warning("Please enter the food name.")

    elif menu == "View Available Food":

        st.header("Available Food")

        df = pd.read_sql(
            """
            SELECT f.food_id, f.food_name, f.quantity,
                   f.expiry_time, r.restaurant_name, r.location
            FROM food_listings f
            JOIN restaurants r ON f.restaurant_id = r.restaurant_id
            WHERE f.status = 'Available'
            """,
            connection
        )

        st.dataframe(df, use_container_width=True)

    elif menu == "Request Food":

        st.header("Request Food Donation")

        cursor.execute(
            "SELECT ngo_id, ngo_name FROM ngos"
        )

        ngos = cursor.fetchall()

        ngo_options = {
            name: ngo_id for ngo_id, name in ngos
        }

        cursor.execute(
            """
            SELECT food_id, food_name, quantity
            FROM food_listings
            WHERE status = 'Available'
            """
        )

        foods = cursor.fetchall()

        if ngos and foods:

            ngo_name = st.selectbox(
                "Select NGO", list(ngo_options.keys())
            )

            food_options = {
                f"{food_name} - {quantity} units (ID: {food_id})": food_id
                for food_id, food_name, quantity in foods
            }

            with st.form("request_form"):

                selected_food = st.selectbox(
                    "Select Food", list(food_options.keys())
                )

                submit = st.form_submit_button("Request Donation")

                if submit:

                    food_id = food_options[selected_food]
                    ngo_id = ngo_options[ngo_name]

                    cursor.execute(
                        """
                        INSERT INTO donations
                        (food_id, ngo_id, donation_date, donation_status)
                        VALUES (%s, %s, CURDATE(), 'Pending')
                        """,
                        (food_id, ngo_id)
                    )

                    cursor.execute(
                        """
                        UPDATE food_listings
                        SET status = 'Requested'
                        WHERE food_id = %s
                        """,
                        (food_id,)
                    )

                    connection.commit()

                    st.success("Donation request submitted successfully!")

        else:
            st.info("No NGOs or available food listings found.")

    elif menu == "View Donations":

        st.header("Donation Records")

        df = pd.read_sql(
            """
            SELECT d.donation_id, f.food_name, n.ngo_name,
                   d.donation_date, d.donation_status
            FROM donations d
            JOIN food_listings f ON d.food_id = f.food_id
            JOIN ngos n ON d.ngo_id = n.ngo_id
            """,
            connection
        )

        st.dataframe(df, use_container_width=True)

    cursor.close()
    connection.close()

else:
    st.error("Database connection failed.")
