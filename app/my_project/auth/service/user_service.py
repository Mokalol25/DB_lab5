from app.my_project.auth.dao.user_dao import UserDAO

class UserService:
    def __init__(self, dao: UserDAO):
        self.dao = dao

    def get_all(self):
        return self.dao.get_all()

    def get_by_id(self, user_id):
        return self.dao.get_by_id(user_id)

    def create(self, data):
        return self.dao.create(
            username=data.get('username'),
            email=data.get('email'),
            password_hash=data.get('password_hash')
        )

    def update(self, user_id, data):
        return self.dao.update(
            user_id=user_id,
            username=data.get('username'),
            email=data.get('email')
        )

    def delete(self, user_id):
        return self.dao.delete(user_id)
    
    def insert_10_nonames(self):
        return self.dao.insert_10_nonames()

    def run_cursor_split(self):
        return self.dao.run_cursor_split()
    
    def get_users_log(self):
        return self.dao.get_users_log()

    # --- НОВІ МЕТОДИ ---
    def insert_user_stat(self, user_id, matches, points):
        return self.dao.insert_user_stat(user_id, matches, points)

    def insert_server_member_by_name(self, username, server_name):
        return self.dao.insert_server_member_by_name(username, server_name)

    def show_max_points(self):
        return self.dao.show_max_points()

    def test_prevent_member_delete(self):
        return self.dao.test_prevent_member_delete()