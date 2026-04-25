import re
import time
from typing import List, Optional
import platform

from bs4 import BeautifulSoup
from selenium import webdriver
from selenium.webdriver.chrome.service import Service
from selenium.webdriver.chrome.options import Options
from selenium.webdriver.common.keys import Keys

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
    #driver2: any = 0,
    headless: bool = True,
    driver_path: Optional[str] = None
) -> List[str]:
    """
    Use Selenium to load Pinterest search results, scroll to lazy-load pins,
    then extract the full-res "originals" image URLs from each <img> tag.
    """
    opts = Options()
    if headless:
        opts.add_argument("--headless")
    opts.add_argument("--no-sandbox")
    opts.add_argument("--disable-gpu")
    opts.add_argument("--disable-dev-shm-usage")
    opts.add_argument("--window-size=1920,1080")

    system = platform.system().lower()

    if system == "linux":
        # In Docker/EC2: use Debian's chromium + your pre-installed chromedriver
        opts.binary_location = "/usr/bin/chromium"
        chromedriver_bin = driver_path or "/usr/local/bin/chromedriver"
        service = Service(executable_path=chromedriver_bin)
        driver = webdriver.Chrome(service=service, options=opts)
    else:
        # On macOS/Windows: let SeleniumManager find chrome & chromedriver on PATH
        if driver_path:
            service = Service(executable_path=driver_path)
            driver = webdriver.Chrome(service=service, options=opts)
        else:
            driver = webdriver.Chrome(options=opts)

    try:
        url = f"https://www.pinterest.com/search/pins/?q={query.replace(' ', '%20')}"
        driver.get(url)
        time.sleep(2)

        body = driver.find_element("tag name", "body")
        for _ in range(scrolls):
            body.send_keys(Keys.PAGE_DOWN)
            #time.sleep(1)

        soup = BeautifulSoup(driver.page_source, "html.parser")
        seen, results = set(), []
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
    #except Exception as e:
    #    print("Unexpected error:", e)