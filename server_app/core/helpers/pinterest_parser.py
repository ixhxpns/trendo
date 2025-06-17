import re
import time
from typing import List, Optional

from bs4 import BeautifulSoup
from selenium import webdriver
from selenium.webdriver.chrome.options import Options
from selenium.webdriver.common.keys import Keys
# 
from selenium.webdriver.chrome.service import Service
from webdriver_manager.chrome import ChromeDriverManager
# 

def extract_original_from_srcset(img_tag: "bs4.element.Tag") -> Optional[str]:
    """
    From an <img> tag’s srcset, pick the URL under /originals/.
    Falls back to the last srcset candidate or the src attribute.
    """
    srcset = img_tag.get("srcset", "")
    # 1) Look specifically for the "originals" URL
    match = re.search(r"(https?://i\.pinimg\.com/originals/[^ ,]+)", srcset)
    if match:
        return match.group(1)
    # 2) Otherwise split on commas, take the last URL candidate
    if srcset:
        candidates = [entry.strip().split()[0] for entry in srcset.split(",") if entry.strip()]
        if candidates:
            return candidates[-1]
    # 3) Fallback to the src attribute
    return img_tag.get("src")

def scrape_pinterest_image_urls(
    query: str,
    max_images: int = 10,
    scrolls: int = 3,
    headless: bool = True,
    driver_path: Optional[str] = None
) -> List[str]:
    """
    Use Selenium to load Pinterest search results, scroll to lazy-load pins,
    then extract the full-res "originals" image URLs from each <img> tag.
    """
    # --- Configure ChromeDriver ---
    opts = Options()
    if headless:
        opts.add_argument("--headless")
    opts.add_argument("--disable-gpu")
    opts.add_argument("--no-sandbox")
    opts.add_argument("--window-size=1920,1080")

    # driver = (
    #     webdriver.Chrome(executable_path=driver_path, options=opts)
    #     if driver_path
    #     else webdriver.Chrome(options=opts)
    # )
    service = Service(ChromeDriverManager().install())
    driver = webdriver.Chrome(service=service, options=opts)
    try:
        # --- Load the search page ---
        url = f"https://www.pinterest.com/search/pins/?q={query.replace(' ', '%20')}"
        driver.get(url)
        time.sleep(2)  # allow initial JS & images to load

        # --- Scroll to load more pins ---
        body = driver.find_element("tag name", "body")
        for _ in range(scrolls):
            body.send_keys(Keys.PAGE_DOWN)
            time.sleep(1)

        # --- Parse rendered HTML ---
        soup = BeautifulSoup(driver.page_source, "html.parser")
        seen = set()
        results: List[str] = []

        # --- Extract originals URLs ---
        for img in soup.find_all("img", src=True):
            orig = extract_original_from_srcset(img)
            if orig and "pinimg.com/originals/" in orig and orig not in seen:
                seen.add(orig)
                results.append(orig)
                if len(results) >= max_images:
                    break

        return results

    finally:
        driver.quit()