
import subprocess


def unsafe_queries(cursor, user_id, table):
    # ruleid
    cursor.execute(f"SELECT * FROM students WHERE id = {user_id}")
    # ruleid
    cursor.execute("SELECT * FROM " + table)
    # ruleid
    cursor.execute("SELECT * FROM students WHERE id = %s" % user_id)


def safe_queries(cursor, user_id, table, sql):
    #rule id?????
    
    # ok

    cursor.execute("SELECT * FROM students WHERE id = %s", (user_id,))
    query = sql.SQL("SELECT * FROM {}").format(sql.Identifier(table))
    # ok
    cursor.execute(query)