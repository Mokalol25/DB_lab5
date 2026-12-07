import mysql.connector

class UserDAO:
    def __init__(self, config):
        self.config = config

    def _get_connection(self):
        return mysql.connector.connect(**self.config)

    def get_all(self):
        with self._get_connection() as db:
            with db.cursor(dictionary=True) as cursor:  
                cursor.execute("SELECT id, username, email, created_at FROM users")
                return cursor.fetchall()

    def get_by_id(self, user_id):
        with self._get_connection() as db:
            with db.cursor(dictionary=True) as cursor:
                cursor.execute("SELECT id, username, email, created_at FROM users WHERE id = %s", (user_id,))
                return cursor.fetchone()

    def create(self, username, email, password_hash):
        with self._get_connection() as db:
            with db.cursor() as cursor:
                query = "INSERT INTO users (username, email, password_hash) VALUES (%s, %s, %s)"
                cursor.execute(query, (username, email, password_hash))
                db.commit()
                return cursor.lastrowid

    def update(self, user_id, username, email):
        with self._get_connection() as db:
            with db.cursor() as cursor:
                query = "UPDATE users SET username = %s, email = %s WHERE id = %s"
                cursor.execute(query, (username, email, user_id))
                db.commit()
                return cursor.rowcount

    def delete(self, user_id):
        with self._get_connection() as db:
            with db.cursor() as cursor:
                cursor.execute("DELETE FROM users WHERE id = %s", (user_id,))
                db.commit()
                return cursor.rowcount
    
    def insert_10_nonames(self):
        with self._get_connection() as db:
            with db.cursor() as cursor:
                cursor.callproc('insert_10_nonames')
                
                # ОСЬ ЦЕЙ РЯДОК ОБОВ'ЯЗКОВИЙ, БЕЗ НЬОГО БАЗА НЕ ЗБЕРІГАЄ РЕЗУЛЬТАТ!
                db.commit()

    def run_cursor_split(self):
        with self._get_connection() as db:
            with db.cursor() as cursor:
                cursor.callproc('cursor_random_split')
                db.commit()
                return True
    
    def get_users_log(self):
        with self._get_connection() as db:
            with db.cursor(dictionary=True) as cursor:
                cursor.execute("SELECT * FROM users_log ORDER BY action_time DESC")
                return cursor.fetchall()

    # --- методи для тригерів та процедур ---
    def insert_user_stat(self, user_id, matches, points):
        with self._get_connection() as db:
            with db.cursor() as cursor:
                cursor.callproc('insert_user_stat', (user_id, matches, points))
                db.commit()

    def insert_server_member_by_name(self, username, server_name):
        with self._get_connection() as db:
            with db.cursor() as cursor:
                cursor.callproc('insert_server_member_by_name', (username, server_name))
                db.commit()

    def show_max_points(self):
        with self._get_connection() as db:
            with db.cursor() as cursor:
                cursor.callproc('show_max_points')
                for result in cursor.stored_results():
                    return result.fetchone()[0]

    def test_prevent_member_delete(self):
        with self._get_connection() as db:
            with db.cursor() as cursor:
                cursor.execute("DELETE FROM server_members LIMIT 1")
                db.commit()