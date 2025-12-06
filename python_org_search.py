"""This script uses Selenium to search for "pycon" on python.org.

- 2. Getting Started — Selenium Python Bindings 2 documentation
  https://selenium-python.readthedocs.io/getting-started.html
"""

from selenium import webdriver
from selenium.webdriver.chrome.options import Options
from selenium.webdriver.common.by import By
from selenium.webdriver.common.keys import Keys


def _build_driver() -> webdriver.Chrome:
    options = Options()
    options.add_argument("--headless")
    options.add_argument("--disable-dev-shm-usage")
    return webdriver.Chrome(options=options)


driver = _build_driver()
driver.get("http://www.python.org")
assert "Python" in driver.title
elem = driver.find_element(By.NAME, "q")
elem.clear()
elem.send_keys("pycon")
elem.send_keys(Keys.RETURN)
assert "No results found." not in driver.page_source
driver.close()
