import os
import time
from dotenv import load_dotenv
from selenium import webdriver
from selenium.webdriver.common.by import By
from selenium.webdriver.support.ui import WebDriverWait
from selenium.webdriver.support import expected_conditions as EC
from selenium.webdriver.chrome.service import Service
from selenium.webdriver.chrome.options import Options
from selenium.common.exceptions import TimeoutException, NoSuchElementException


class WebsiteLoginAutomator:
    def __init__(self):

        # Load environment variables
        load_dotenv()
        
        self.website_url = os.getenv('WEBSITE_URL')
        self.username = os.getenv('USERNAME')
        self.password = os.getenv('PASSWORD')
        self.headless = os.getenv('HEADLESS', 'false').lower() == 'true'
        self.timeout = int(os.getenv('BROWSER_TIMEOUT', '10'))
        
        
        if not all([self.website_url, self.username, self.password]):
            raise ValueError("Missing required environment variables. Please check your .env file.")
        
        self.driver = None
        self.wait = None

    def setup_driver(self):
        
        print("Setting up Chrome WebDriver...")
        
        chrome_options = Options()
        if self.headless:
            chrome_options.add_argument("--headless")
        
        chrome_options.add_argument("--no-sandbox")
        chrome_options.add_argument("--disable-dev-shm-usage")
        chrome_options.add_argument("--disable-gpu")
        chrome_options.add_argument("--window-size=1920,1080")
        
        # Use local ChromeDriver
        chromedriver_path = os.path.join(os.path.dirname(__file__), 'chromedriver')
        if os.path.exists(chromedriver_path):
            service = Service(chromedriver_path)
        else:
            # Fallback to system PATH
            service = Service()
        
        self.driver = webdriver.Chrome(service=service, options=chrome_options)
        self.wait = WebDriverWait(self.driver, self.timeout)
        
        print("Chrome WebDriver setup complete!")

    def find_login_fields(self):
      
        username_field = None
        password_field = None
        
        # Common selectors for username/email fields
        username_selectors = [
            "input[type='email']",
            "input[type='text'][name*='user']",
            "input[type='text'][name*='email']",
            "input[name='username']",
            "input[name='email']",
            "input[id*='user']",
            "input[id*='email']",
            "input[placeholder*='user' i]",
            "input[placeholder*='email' i]",
            "#username",
            "#email",
            ".username input",
            ".email input"
        ]
        
        # Common selectors for password fields
        password_selectors = [
            "input[type='password']",
            "input[name='password']",
            "input[id='password']",
            "#password",
            ".password input"
        ]
        
        # Try to find username field
        for selector in username_selectors:
            try:
                username_field = self.driver.find_element(By.CSS_SELECTOR, selector)
                print(f"Found username field using selector: {selector}")
                break
            except NoSuchElementException:
                continue
        
        # Try to find password field
        for selector in password_selectors:
            try:
                password_field = self.driver.find_element(By.CSS_SELECTOR, selector)
                print(f"Found password field using selector: {selector}")
                break
            except NoSuchElementException:
                continue
        
        return username_field, password_field

    def find_login_button(self):
       
        button_selectors = [
            "button[type='submit']",
            "input[type='submit']",
            "button:contains('Log in')",
            "button:contains('Login')",
            "button:contains('Sign in')",
            "button:contains('Sign In')",
            "*[role='button']:contains('Log')",
            ".login-button",
            ".signin-button",
            "#login-button",
            "#signin-button"
        ]
        
        for selector in button_selectors:
            try:
                # Handle text-based selectors differently
                if ':contains(' in selector:
                    # Use XPath for text-based matching
                    xpath = f"//*[contains(text(), 'Log') or contains(text(), 'Sign')]"
                    button = self.driver.find_element(By.XPATH, xpath)
                else:
                    button = self.driver.find_element(By.CSS_SELECTOR, selector)
                
                print(f"Found login button using selector: {selector}")
                return button
            except NoSuchElementException:
                continue
        
        # If no specific button found, try to find any button
        try:
            buttons = self.driver.find_elements(By.TAG_NAME, "button")
            if buttons:
                print("Using first available button as login button")
                return buttons[0]
        except NoSuchElementException:
            pass
        
        return None

    def login(self):
        
        print(f"Navigating to: {self.website_url}")
        self.driver.get(self.website_url)
        
        # Wait for page to load
        time.sleep(2)
        
        # Find login fields
        print("Searching for login fields...")
        username_field, password_field = self.find_login_fields()
        
        if not username_field:
            print(" Could not find username/email field!")
            return False
        
        if not password_field:
            print(" Could not find password field!")
            return False
        
        # Fill in credentials
        print("Filling in credentials...")
        username_field.clear()
        username_field.send_keys(self.username)
        
        password_field.clear()
        password_field.send_keys(self.password)
        
        print("Credentials entered successfully")
        
        # Find and click login button
        login_button = self.find_login_button()
        if login_button:
            print("Clicking login button...")
            login_button.click()
        else:
            print("Could not find login button, trying to submit form...")
            password_field.submit()
        
        # Wait a moment for login to process
        time.sleep(3)
        
        # Check if login was successful (you might need to customize this)
        current_url = self.driver.current_url
        if current_url != self.website_url:
            print("Login appears successful - URL changed after login")
            return True
        else:
            print("login status unclear - URL did not change")
            return False

    def run(self):
        """Main method to run the login automation."""
        try:
            print("Starting website login automation...")
            print(f"Target website: {self.website_url}")
            print(f"Username: {self.username}")
            
            self.setup_driver()
            success = self.login()
            
            if success:
                print("Login automation completed successfully!")
            else:
                print("Login automation completed with uncertain status")
            
            # Keep browser open for a few seconds to see the result
            print("Keeping browser open for seconds...")
            time.sleep(10)
            
        except Exception as e:
            print(f" Error during login automation: {str(e)}")
            return False
        finally:
            if self.driver:
                print("Closing browser...")
                self.driver.quit()
        
        return True


def main():
    
    try:
        automator = WebsiteLoginAutomator()
        automator.run()
    except ValueError as e:
        print(f"Configuration Error: {str(e)}")
        print("Please check your .env file and ensure all required variables are set.")
    except Exception as e:
        print(f"Unexpected Error: {str(e)}")


if __name__ == "__main__":
    main()