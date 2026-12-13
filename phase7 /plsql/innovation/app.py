# =====================================================================
# * Name:         Ihirwe Benie
# * Student ID:   28806
# * Group:        C
# * Project Name: Smart Pharmacy Medicine Stock Management System (C_28806_Ihirwe_healthcare_DB)
# * Object:       innovation/app.py (Phase VII Interactive Streamlit Console)
# =====================================================================

import os
import pandas as pd
import psycopg2
import streamlit as st

st.set_page_config(
    page_title="Smart Pharmacy Stock Console - C_28806_Ihirwe_healthcare_DB",
    layout="wide",
)

DB_HOST = os.getenv("DB_HOST", "localhost")
DB_PORT = int(os.getenv("DB_PORT", "5432"))
DB_NAME = os.getenv("DB_NAME", "C_28806_Ihirwe_healthcare_DB")
DB_USER = os.getenv("DB_USER", "pharmacy_clerk")
DB_PASSWORD = os.getenv("DB_PASSWORD", "")


def get_connection():
    if not DB_PASSWORD:
        raise RuntimeError(
            "DB_PASSWORD environment variable is not set. "
            "Set DB_HOST, DB_PORT, DB_NAME, DB_USER, and DB_PASSWORD in PowerShell first."
        )
    return psycopg2.connect(
        host=DB_HOST,
        port=DB_PORT,
        dbname=DB_NAME,
        user=DB_USER,
        password=DB_PASSWORD,
    )


@st.cache_data(ttl=15)
def load_df(sql: str, params: tuple = ()) -> pd.DataFrame:
    with get_connection() as conn:
        return pd.read_sql_query(sql, conn, params=params)


st.title("Smart Pharmacy Medicine Stock Management System")
st.caption("Database: C_28806_Ihirwe_healthcare_DB | Schema: healthcare | Author: Ihirwe Benie (ID: 28806, Group C)")

with st.sidebar:
    st.header("Connection & Filters")
    st.text(f"Host: {DB_HOST}:{DB_PORT}")
    st.text(f"Database: {DB_NAME}")
    st.text(f"Role: {DB_USER}")
    search_term = st.text_input("Search medicine or generic name")
    only_deficit = st.checkbox("Show only medicines with reorder deficit", value=False)
    audit_limit = st.slider("Audit log rows to display", min_value=10, max_value=200, value=50, step=10)
    if st.button("Clear Cache & Refresh"):
        st.cache_data.clear()
        st.rerun()

tab1, tab2, tab3, tab4 = st.tabs([
    "Stock & Reorder Monitor",
    "Batch Expiry & Valuation",
    "Trigger & Rule Check",
    "Audit Log (ALLOWED / DENIED)",
])

with tab1:
    st.subheader("Live Medicine Stock & Reorder Deficit")
    try:
        sql_stock = """
            SELECT
                m.medicine_id,
                m.medicine_name,
                m.generic_name,
                m.category,
                COALESCE(SUM(b.quantity_in_stock), 0)::int AS stock_qty,
                m.reorder_level,
                GREATEST(m.reorder_level - COALESCE(SUM(b.quantity_in_stock), 0)::int, 0) AS reorder_deficit,
                m.unit_price,
                ROUND((COALESCE(SUM(b.quantity_in_stock), 0) * m.unit_price)::numeric, 2) AS stock_value
            FROM healthcare.medicines m
            LEFT JOIN healthcare.medicine_batches b
                ON b.medicine_id = m.medicine_id
            WHERE (
                %s = ''
                OR m.medicine_name ILIKE %s
                OR COALESCE(m.generic_name, '') ILIKE %s
            )
            GROUP BY
                m.medicine_id,
                m.medicine_name,
                m.generic_name,
                m.category,
                m.reorder_level,
                m.unit_price
            ORDER BY m.medicine_id;
        """
        pattern = f"%{search_term.strip()}%"
        df_stock = load_df(sql_stock, (search_term.strip(), pattern, pattern))
        if only_deficit:
            df_stock = df_stock[df_stock["reorder_deficit"] > 0]

        c1, c2, c3 = st.columns(3)
        c1.metric("Tracked Medicines", len(df_stock))
        c2.metric("Total Units in Stock", int(df_stock["stock_qty"].sum()) if not df_stock.empty else 0)
        c3.metric("Total Stock Value", f"{df_stock['stock_value'].sum():,.2f}" if not df_stock.empty else "0.00")

        st.dataframe(df_stock, use_container_width=True)
    except Exception as exc:
        st.error(f"Could not load medicines: {exc}")

with tab2:
    st.subheader("Batch Expiry & Valuation")
    try:
        sql_batches = """
            SELECT
                b.batch_id,
                m.medicine_name,
                b.batch_number,
                b.quantity_in_stock,
                b.received_date,
                b.expiry_date,
                (b.expiry_date - CURRENT_DATE) AS days_to_expiry,
                ROUND((b.quantity_in_stock * m.unit_price)::numeric, 2) AS batch_value
            FROM healthcare.medicine_batches b
            JOIN healthcare.medicines m
                ON m.medicine_id = b.medicine_id
            ORDER BY b.expiry_date ASC, b.batch_id ASC;
        """
        df_batches = load_df(sql_batches)
        st.dataframe(df_batches, use_container_width=True)
    except Exception as exc:
        st.error(f"Could not load batches: {exc}")

with tab3:
    st.subheader("Trigger & Rule Check")
    try:
        sql_trgs = """
            SELECT
                tgname AS trigger_name,
                relname AS table_name,
                CASE WHEN tgenabled = 'O' THEN 'ENABLED' ELSE 'DISABLED' END AS status
            FROM pg_trigger t
            JOIN pg_class c ON c.oid = t.tgrelid
            JOIN pg_namespace n ON n.oid = c.relnamespace
            WHERE n.nspname = 'healthcare'
              AND NOT tgisinternal
            ORDER BY relname, tgname;
        """
        df_trgs = load_df(sql_trgs)
        st.dataframe(df_trgs, use_container_width=True)
    except Exception as exc:
        st.error(f"Could not load triggers: {exc}")

with tab4:
    st.subheader("Recent Audit Log Events")
    try:
        sql_audit = """
            SELECT *
            FROM healthcare.audit_log
            ORDER BY 1 DESC
            LIMIT %s;
        """
        df_audit = load_df(sql_audit, (audit_limit,))
        st.dataframe(df_audit, use_container_width=True)
    except Exception as exc:
        st.error(f"Could not load audit log: {exc}")