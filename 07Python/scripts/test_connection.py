from dotenv import dotenv_values
from sqlalchemy import create_engine, text
from sqlalchemy.engine import URL

config = dotenv_values(".env")

connection_url = URL.create(
    drivername="postgresql+psycopg",
    username=config["DB_USER"],
    password=config["DB_PASSWORD"],
    host=config["DB_HOST"],
    port=int(config["DB_PORT"]),
    database=config["DB_NAME"]
)

engine = create_engine(connection_url)

with engine.connect() as connection:
    result = connection.execute(
        text("SELECT current_database(), current_user;")
    )

    print(result.fetchone())
    print("PostgreSQL connection successful!")

engine.dispose()

