"""
Database connection and setup.
"""

import os
import psycopg2
from psycopg2.extras import RealDictCursor
from sqlalchemy import create_engine, text
from sqlalchemy.orm import sessionmaker
from typing import Optional
import logging

# Setup logging
log_path = os.path.join(os.path.dirname(__file__), '..', 'logs', 'app.log')
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

class DatabaseManager:
    """Handles database connections and basic operations"""

    def __init__(self, database_url: Optional[str] = None):
        self.database_url = database_url or os.getenv(
            'DATABASE_URL',
            'postgresql://dev_user:dev_password@localhost:5432/soccer_analytics'
        )
        self.engine = None
        self.Session = None

    def connect(self):
        """Create SQLAlchemy engine and session factory"""
        try:
            # Engine creates and manages db connections
            self.engine = create_engine(self.database_url, echo=False)
            self.Session = sessionmaker(bind=self.engine)
            logger.info("Database connection established")
            return True
        except Exception as e:
            logger.error(f"Failed to connect to database: {e}")
            return False
    
    def get_session(self):
        """Get new db session"""
        if not self.Session:
            self.connect()
        return self.Session()
    
    def execute_sql_file(self, file_path: str):
        """Execute SQL commands from file"""
        try:
            # read file into commands string
            with open(file_path, 'r') as file:
                commands = file.read()
            
            with self.engine.begin() as conn:
                # split commands on ;, strip whitespace
                for command in commands.split(';'):
                    command = command.strip()
                    # command is not null and not a comment, execute
                    if command and not command.startswith('--'):
                        conn.execute(text(command))
            
            logger.info(f"Successfully executed SQL file: {file_path}")
            return True
        except Exception as e:
            logger.error(f"Failed to execute SQL file: {e}")
            return False
        
    def test_connection(self):
        """Test database connection and return info"""
        try:
            with self.engine.connect() as conn:
                result = conn.execute(text("SELECT version()"))
                version = result.fetchone()[0]
                logger.info(f"Connect to: {version}")

                # check if main tables exist
                result = conn.execute(text("""
                    SELECT table_name
                    FROM information_schema.tables
                    WHERE table_schema = 'public'
                    AND table_name in ('teams', 'players', 'matches')
                """))
                tables = [row[0] for row in result.fetchall()]
                logger.info(f"Found tables: {tables}")

                return True
        
        except Exception as e:
            logger.error(f"Connection test failed: {e}")
            return False