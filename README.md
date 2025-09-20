# Website Login Automation

This Python project automates website login using Selenium WebDriver. It reads login credentials from environment variables for security and flexibility.

## Features

- 🔐 Secure credential management using environment variables
- 🌐 Works with most standard login forms
- 🤖 Automatic detection of username/email and password fields
- 🚀 Smart login button detection
- 🎛️ Configurable browser settings (headless mode, timeout)
- 📝 Detailed logging and status feedback

## Prerequisites

- Python 3.7 or higher
- Google Chrome browser (for ChromeDriver)
- Internet connection

## Installation

1. **Clone or download this project** to your local machine

2. **Navigate to the project directory:**
   ```bash
   cd login_test
   ```

3. **Install the required Python packages:**
   ```bash
   pip install -r requirements.txt
   ```

## Configuration

1. **Create your environment file:**
   ```bash
   cp .env.example .env
   ```

2. **Edit the `.env` file** with your actual website details:
   ```env
   WEBSITE_URL=https://your-target-website.com/login
   USERNAME=your_username_or_email
   PASSWORD=your_password
   HEADLESS=false
   BROWSER_TIMEOUT=10
   ```

### Configuration Options

- **WEBSITE_URL** (required): The full URL of the login page
- **USERNAME** (required): Your username, email, or user ID
- **PASSWORD** (required): Your password
- **HEADLESS** (optional): Set to `true` to run browser in background (default: `false`)
- **BROWSER_TIMEOUT** (optional): Timeout in seconds for finding elements (default: `10`)

## Usage

Run the automation script:

```bash
python login_automation.py
```

### What the script does:

1. 🌐 Opens Chrome browser and navigates to your specified website
2. 🔍 Automatically detects login form fields (username/email and password)
3. ✍️ Fills in your credentials from the environment variables
4. 🖱️ Finds and clicks the login button (or submits the form)
5. ✅ Reports success/failure status
6. ⏱️ Keeps the browser open for 10 seconds so you can see the result

## Supported Website Types

The script works with most standard login forms that use:
- Email/username input fields
- Password input fields
- Submit buttons or login buttons

### Common field patterns detected:
- `input[type='email']`
- `input[name='username']` or `input[name='email']`
- `input[type='password']`
- `button[type='submit']` or buttons containing "Login"/"Sign in" text

## Troubleshooting

### Common Issues

**1. "Missing required environment variables" error:**
- Make sure your `.env` file exists and contains all required variables
- Check that variable names are spelled correctly (case-sensitive)

**2. "Could not find username/email field" error:**
- The website might use non-standard field names
- Try inspecting the website's HTML to identify the correct selectors
- You may need to modify the `username_selectors` list in the script

**3. ChromeDriver issues:**
- The script automatically downloads ChromeDriver using `webdriver-manager`
- Make sure you have Google Chrome installed
- If issues persist, try updating Chrome to the latest version

**4. Login unsuccessful:**
- Verify your credentials are correct
- Some websites have additional security measures (CAPTCHA, 2FA)
- The website might redirect to a different URL after login

### Advanced Customization

If the automatic field detection doesn't work for your target website, you can:

1. **Inspect the website's HTML** to find the exact selectors for login fields
2. **Modify the selectors** in the `find_login_fields()` method
3. **Add custom logic** for specific websites in the `login()` method

## Security Notes

- ⚠️ **Never commit the `.env` file** to version control systems
- ⚠️ **Use strong, unique passwords** for your accounts
- ⚠️ **Be cautious** when running automation scripts on production websites
- ✅ **Test first** on development/staging environments when possible

## File Structure

```
login_test/
├── login_automation.py    # Main automation script
├── requirements.txt       # Python dependencies
├── .env                  # Your configuration (create from .env.example)
├── .env.example          # Example configuration file
└── README.md             # This documentation
```

## Dependencies

- **selenium**: Web browser automation
- **python-dotenv**: Environment variable management
- **chromedriver**: Included in the project (matches Chrome version 140.0.7339.185)

## License

This project is provided as-is for educational and personal use. Use responsibly and in accordance with websites' terms of service.

## Support

If you encounter issues:
1. Check the troubleshooting section above
2. Verify your `.env` configuration
3. Test with a simple website first
4. Check the console output for detailed error messages