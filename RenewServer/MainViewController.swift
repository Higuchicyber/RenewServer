import UIKit
import WebKit

final class MainViewController: UIViewController {
    private enum Tab {
        case tempMail
        case generator
        case rithmic
    }

    private let tempMailURL = URL(string: "https://temp-mail.org/en/")!
    private let rithmicURL = URL(string: "https://signup.rithmic.com/apps.html#sign-up&customer=AMPGlobal")!

    private let firstNames = ["William", "James", "Robert", "Michael", "David", "Daniel", "Matthew", "Anthony", "Joseph", "Samuel", "Andrew", "Ryan"]
    private let lastNames = ["Gonzalez", "Miller", "Wilson", "Anderson", "Thomas", "Jackson", "White", "Harris", "Martin", "Clark", "Lewis", "Walker"]
    private let streets = ["Lincoln Ln", "Maple Ave", "Cedar St", "Sunset Dr", "River Rd", "Oakwood Blvd", "Highland Ave", "Park Lane", "Madison St", "Lake View Rd"]
    private let cities = ["Phoenix", "Austin", "Denver", "Orlando", "Dallas", "Atlanta", "Tampa", "Columbus", "Mesa", "Raleigh"]
    private let states = ["AZ", "TX", "CO", "FL", "TX", "GA", "FL", "OH", "AZ", "NC"]
    private let zips = ["85001", "73301", "80202", "32801", "75201", "30301", "33602", "43215", "85201", "27601"]

    private var activeTab = Tab.tempMail
    private var tempMailLoaded = false
    private var rithmicLoaded = false
    private var profile = Profile()

    private let rootStack = UIStackView()
    private let tabStack = UIStackView()
    private let actionStack = UIStackView()
    private let contentContainer = UIView()
    private let progressView = UIProgressView(progressViewStyle: .bar)

    private var tempMailWebView: WKWebView!
    private var rithmicWebView: WKWebView!
    private let generatorScrollView = UIScrollView()
    private let generatorStack = UIStackView()

    private let tempMailButton = UIButton(type: .system)
    private let generatorButton = UIButton(type: .system)
    private let rithmicButton = UIButton(type: .system)
    private let homeButton = UIButton(type: .system)
    private let refreshButton = UIButton(type: .system)

    private let firstNameValue = UILabel()
    private let lastNameValue = UILabel()
    private let emailValue = UILabel()
    private let passwordValue = UILabel()
    private let confirmPasswordValue = UILabel()
    private let phoneValue = UILabel()
    private let streetValue = UILabel()
    private let cityValue = UILabel()
    private let stateValue = UILabel()
    private let zipValue = UILabel()

    override func viewDidLoad() {
        super.viewDidLoad()
        generateRandomProfile(keepEmail: false)
        buildScreen()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        view.backgroundColor = Palette.background
    }

    private func buildScreen() {
        view.backgroundColor = Palette.background
        configureRootStack()
        configureToolbars()
        configureWebViews()
        configureGeneratorView()
        configureProgress()

        view.addSubview(rootStack)
        rootStack.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            rootStack.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),
            rootStack.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor),
            rootStack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            rootStack.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])

        rootStack.addArrangedSubview(tabStack)
        rootStack.addArrangedSubview(actionStack)
        rootStack.addArrangedSubview(progressView)
        rootStack.addArrangedSubview(contentContainer)

        progressView.heightAnchor.constraint(equalToConstant: 3).isActive = true

        addFullFrameSubview(tempMailWebView, to: contentContainer)
        addFullFrameSubview(generatorScrollView, to: contentContainer)
        addFullFrameSubview(rithmicWebView, to: contentContainer)

        tempMailButton.addTarget(self, action: #selector(showTempMail), for: .touchUpInside)
        generatorButton.addTarget(self, action: #selector(showGenerator), for: .touchUpInside)
        rithmicButton.addTarget(self, action: #selector(showRithmic), for: .touchUpInside)
        homeButton.addTarget(self, action: #selector(goHome), for: .touchUpInside)
        refreshButton.addTarget(self, action: #selector(refreshActiveTab), for: .touchUpInside)

        switchTab(.tempMail)
    }

    private func configureRootStack() {
        rootStack.axis = .vertical
        rootStack.spacing = 0
        rootStack.backgroundColor = Palette.background
    }

    private func configureToolbars() {
        [tabStack, actionStack].forEach { stack in
            stack.axis = .horizontal
            stack.distribution = .fillEqually
            stack.spacing = 8
            stack.layoutMargins = UIEdgeInsets(top: 6, left: 8, bottom: 6, right: 8)
            stack.isLayoutMarginsRelativeArrangement = true
            stack.backgroundColor = Palette.toolbar
            stack.heightAnchor.constraint(equalToConstant: 56).isActive = true
        }

        configureButton(tempMailButton, title: "Temp Mail")
        configureButton(generatorButton, title: "Generator")
        configureButton(rithmicButton, title: "Rithmic")
        configureButton(homeButton, title: "Home")
        configureButton(refreshButton, title: "Refresh")

        tabStack.addArrangedSubview(tempMailButton)
        tabStack.addArrangedSubview(generatorButton)
        tabStack.addArrangedSubview(rithmicButton)
        actionStack.addArrangedSubview(homeButton)
        actionStack.addArrangedSubview(refreshButton)
    }

    private func configureProgress() {
        progressView.progressTintColor = Palette.accent
        progressView.trackTintColor = Palette.toolbar
        progressView.isHidden = true
    }

    private func configureWebViews() {
        tempMailWebView = makeWebView()
        rithmicWebView = makeWebView()
    }

    private func configureGeneratorView() {
        generatorScrollView.backgroundColor = Palette.background
        generatorScrollView.alwaysBounceVertical = true
        generatorScrollView.addSubview(generatorStack)

        generatorStack.axis = .vertical
        generatorStack.spacing = 12
        generatorStack.layoutMargins = UIEdgeInsets(top: 18, left: 18, bottom: 18, right: 18)
        generatorStack.isLayoutMarginsRelativeArrangement = true
        generatorStack.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            generatorStack.leadingAnchor.constraint(equalTo: generatorScrollView.contentLayoutGuide.leadingAnchor),
            generatorStack.trailingAnchor.constraint(equalTo: generatorScrollView.contentLayoutGuide.trailingAnchor),
            generatorStack.topAnchor.constraint(equalTo: generatorScrollView.contentLayoutGuide.topAnchor),
            generatorStack.bottomAnchor.constraint(equalTo: generatorScrollView.contentLayoutGuide.bottomAnchor),
            generatorStack.widthAnchor.constraint(equalTo: generatorScrollView.frameLayoutGuide.widthAnchor)
        ])

        let title = UILabel()
        title.text = "Auto-Fill Generator"
        title.textColor = .white
        title.font = .systemFont(ofSize: 26, weight: .semibold)

        let subtitle = UILabel()
        subtitle.text = "Random semua data. Email dan password ambil dari Temp Mail."
        subtitle.textColor = Palette.secondaryText
        subtitle.font = .systemFont(ofSize: 14)
        subtitle.numberOfLines = 0

        generatorStack.addArrangedSubview(title)
        generatorStack.addArrangedSubview(subtitle)
        addFieldCard(label: "FIRST NAME", valueLabel: firstNameValue)
        addFieldCard(label: "LAST NAME", valueLabel: lastNameValue)
        addFieldCard(label: "EMAIL", valueLabel: emailValue)
        addFieldCard(label: "PASSWORD", valueLabel: passwordValue)
        addFieldCard(label: "CONFIRM PASSWORD", valueLabel: confirmPasswordValue)
        addFieldCard(label: "PHONE", valueLabel: phoneValue)
        addFieldCard(label: "STREET", valueLabel: streetValue)
        addFieldCard(label: "CITY", valueLabel: cityValue)
        addFieldCard(label: "STATE", valueLabel: stateValue)
        addFieldCard(label: "ZIP", valueLabel: zipValue)

        let randomButton = accentButton(title: "Generate Random")
        randomButton.addTarget(self, action: #selector(generateRandomTapped), for: .touchUpInside)
        generatorStack.addArrangedSubview(randomButton)
        randomButton.heightAnchor.constraint(equalToConstant: 52).isActive = true

        let fillButton = accentButton(title: "Fill In Rithmic Website")
        fillButton.addTarget(self, action: #selector(fillFromGenerator), for: .touchUpInside)
        generatorStack.addArrangedSubview(fillButton)
        fillButton.heightAnchor.constraint(equalToConstant: 52).isActive = true

        updateGeneratorValues()
    }

    private func makeWebView() -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.defaultWebpagePreferences.allowsContentJavaScript = true
        configuration.websiteDataStore = .default()
        configuration.applicationNameForUserAgent = "iOSRenewServerApp"

        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.navigationDelegate = self
        webView.uiDelegate = self
        webView.allowsBackForwardNavigationGestures = true
        webView.backgroundColor = Palette.background
        webView.scrollView.backgroundColor = Palette.background
        webView.addObserver(self, forKeyPath: "estimatedProgress", options: [.new], context: nil)
        return webView
    }

    private func addFieldCard(label: String, valueLabel: UILabel) {
        let card = UIStackView()
        card.axis = .horizontal
        card.alignment = .center
        card.spacing = 12
        card.layoutMargins = UIEdgeInsets(top: 14, left: 18, bottom: 14, right: 12)
        card.isLayoutMarginsRelativeArrangement = true
        card.backgroundColor = Palette.card
        card.layer.cornerRadius = 8

        let textColumn = UIStackView()
        textColumn.axis = .vertical
        textColumn.spacing = 4

        let labelView = UILabel()
        labelView.text = label
        labelView.textColor = Palette.mutedText
        labelView.font = .systemFont(ofSize: 12, weight: .medium)

        valueLabel.textColor = .white
        valueLabel.font = .systemFont(ofSize: 21, weight: .regular)
        valueLabel.numberOfLines = 0
        valueLabel.adjustsFontSizeToFitWidth = true
        valueLabel.minimumScaleFactor = 0.75

        textColumn.addArrangedSubview(labelView)
        textColumn.addArrangedSubview(valueLabel)

        let copyButton = UIButton(type: .system)
        copyButton.setTitle("Copy", for: .normal)
        copyButton.setTitleColor(Palette.accent, for: .normal)
        copyButton.titleLabel?.font = .systemFont(ofSize: 13, weight: .semibold)
        copyButton.addAction(UIAction { [weak valueLabel, weak self] _ in
            UIPasteboard.general.string = valueLabel?.text ?? ""
            self?.showToast("Copied")
        }, for: .touchUpInside)

        card.addArrangedSubview(textColumn)
        card.addArrangedSubview(copyButton)
        generatorStack.addArrangedSubview(card)
    }

    private func configureButton(_ button: UIButton, title: String) {
        var configuration = UIButton.Configuration.filled()
        configuration.title = title
        configuration.baseForegroundColor = .white
        configuration.baseBackgroundColor = Palette.button
        configuration.cornerStyle = .fixed
        configuration.background.cornerRadius = 8
        button.configuration = configuration
        button.titleLabel?.font = .systemFont(ofSize: 14, weight: .semibold)
    }

    private func accentButton(title: String) -> UIButton {
        let button = UIButton(type: .system)
        var configuration = UIButton.Configuration.filled()
        configuration.title = title
        configuration.baseForegroundColor = Palette.darkText
        configuration.baseBackgroundColor = Palette.accent
        configuration.cornerStyle = .fixed
        configuration.background.cornerRadius = 8
        button.configuration = configuration
        button.titleLabel?.font = .systemFont(ofSize: 16, weight: .semibold)
        return button
    }

    private func addFullFrameSubview(_ subview: UIView, to parent: UIView) {
        parent.addSubview(subview)
        subview.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            subview.leadingAnchor.constraint(equalTo: parent.leadingAnchor),
            subview.trailingAnchor.constraint(equalTo: parent.trailingAnchor),
            subview.topAnchor.constraint(equalTo: parent.topAnchor),
            subview.bottomAnchor.constraint(equalTo: parent.bottomAnchor)
        ])
    }

    @objc private func showTempMail() {
        switchTab(.tempMail)
    }

    @objc private func showGenerator() {
        switchTab(.generator)
        syncEmailFromTempMail(fillAfterSync: false)
    }

    @objc private func showRithmic() {
        switchTab(.rithmic)
    }

    private func switchTab(_ tab: Tab) {
        activeTab = tab
        updateButtonStates()

        tempMailWebView.isHidden = tab != .tempMail
        generatorScrollView.isHidden = tab != .generator
        rithmicWebView.isHidden = tab != .rithmic
        progressView.isHidden = tab == .generator

        if tab == .tempMail, !tempMailLoaded {
            tempMailLoaded = true
            tempMailWebView.load(URLRequest(url: tempMailURL))
        } else if tab == .rithmic, !rithmicLoaded {
            rithmicLoaded = true
            rithmicWebView.load(URLRequest(url: rithmicURL))
        }
    }

    private func updateButtonStates() {
        updateTabButton(tempMailButton, isActive: activeTab == .tempMail)
        updateTabButton(generatorButton, isActive: activeTab == .generator)
        updateTabButton(rithmicButton, isActive: activeTab == .rithmic)
    }

    private func updateTabButton(_ button: UIButton, isActive: Bool) {
        button.configuration?.baseBackgroundColor = isActive ? Palette.accent : Palette.button
        button.configuration?.baseForegroundColor = isActive ? Palette.darkText : .white
    }

    @objc private func goHome() {
        switch activeTab {
        case .generator:
            generateRandomProfile(keepEmail: true)
            syncEmailFromTempMail(fillAfterSync: false)
        case .tempMail:
            tempMailLoaded = true
            tempMailWebView.load(URLRequest(url: tempMailURL))
        case .rithmic:
            rithmicLoaded = true
            rithmicWebView.load(URLRequest(url: rithmicURL))
        }
    }

    @objc private func refreshActiveTab() {
        switch activeTab {
        case .generator:
            generateRandomProfile(keepEmail: true)
            syncEmailFromTempMail(fillAfterSync: false)
        case .tempMail:
            tempMailWebView.reload()
        case .rithmic:
            rithmicWebView.reload()
        }
    }

    @objc private func generateRandomTapped() {
        generateRandomProfile(keepEmail: true)
        syncEmailFromTempMail(fillAfterSync: false)
    }

    @objc private func fillFromGenerator() {
        syncEmailFromTempMail(fillAfterSync: true)
    }

    private func syncEmailFromTempMail(fillAfterSync: Bool) {
        tempMailWebView.evaluateJavaScript(emailScript()) { [weak self] result, _ in
            guard let self else {
                return
            }

            let foundEmail = (result as? String)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            guard self.isEmail(foundEmail) else {
                if fillAfterSync {
                    self.showToast("Email Temp Mail belum dijumpai.")
                    self.switchTab(.tempMail)
                }
                self.updateGeneratorValues()
                return
            }

            self.profile.email = foundEmail
            self.profile.password = String(foundEmail.prefix { $0 != "@" })
            self.updateGeneratorValues()

            if fillAfterSync {
                self.fillRithmicWithProfile()
            }
        }
    }

    private func fillRithmicWithProfile() {
        guard isEmail(profile.email) else {
            showToast("Email Temp Mail belum ada.")
            switchTab(.tempMail)
            return
        }

        switchTab(.rithmic)
        if !rithmicLoaded {
            rithmicLoaded = true
            rithmicWebView.load(URLRequest(url: rithmicURL))
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) { [weak self] in
            guard let self else {
                return
            }
            self.rithmicWebView.evaluateJavaScript(self.fillScript()) { [weak self] _, _ in
                self?.showToast("Data sudah fill in ke Rithmic.")
            }
        }
    }

    private func generateRandomProfile(keepEmail: Bool) {
        let cityIndex = Int.random(in: 0..<cities.count)
        profile.firstName = firstNames.randomElement() ?? "William"
        profile.lastName = lastNames.randomElement() ?? "Gonzalez"
        profile.phone = "(\(Int.random(in: 201...989))) \(Int.random(in: 200...999))-\(Int.random(in: 1000...9999))"
        profile.street = "\(Int.random(in: 1000...9999)) \(streets.randomElement() ?? "Lincoln Ln")"
        profile.city = cities[cityIndex]
        profile.state = states[cityIndex]
        profile.zip = zips[cityIndex]

        if !keepEmail {
            profile.email = ""
            profile.password = ""
        }

        updateGeneratorValues()
    }

    private func updateGeneratorValues() {
        firstNameValue.text = profile.firstName
        lastNameValue.text = profile.lastName
        emailValue.text = emptyOrWait(profile.email)
        passwordValue.text = emptyOrWait(profile.password)
        confirmPasswordValue.text = emptyOrWait(profile.password)
        phoneValue.text = profile.phone
        streetValue.text = profile.street
        cityValue.text = profile.city
        stateValue.text = profile.state
        zipValue.text = profile.zip
    }

    private func emptyOrWait(_ value: String) -> String {
        value.isEmpty ? "Tunggu Temp Mail" : value
    }

    private func isEmail(_ value: String) -> Bool {
        value.range(of: #"^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$"#, options: .regularExpression) != nil
    }

    private func showToast(_ message: String) {
        let alert = UIAlertController(title: nil, message: message, preferredStyle: .alert)
        present(alert, animated: true)
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.1) { [weak alert] in
            alert?.dismiss(animated: true)
        }
    }

    override func observeValue(
        forKeyPath keyPath: String?,
        of object: Any?,
        change: [NSKeyValueChangeKey: Any]?,
        context: UnsafeMutableRawPointer?
    ) {
        guard keyPath == "estimatedProgress", let webView = object as? WKWebView, webView === activeWebView else {
            return
        }

        progressView.progress = Float(webView.estimatedProgress)
        progressView.isHidden = activeTab == .generator || webView.estimatedProgress >= 1.0
    }

    private var activeWebView: WKWebView? {
        switch activeTab {
        case .tempMail:
            return tempMailWebView
        case .rithmic:
            return rithmicWebView
        case .generator:
            return nil
        }
    }

    deinit {
        tempMailWebView?.removeObserver(self, forKeyPath: "estimatedProgress")
        rithmicWebView?.removeObserver(self, forKeyPath: "estimatedProgress")
    }
}

extension MainViewController: WKNavigationDelegate, WKUIDelegate {
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        if webView === activeWebView {
            progressView.isHidden = true
        }
    }
}

private extension MainViewController {
    func emailScript() -> String {
        """
        (function(){
          function clean(s){return (s||'').replace(/\\s+/g,' ').trim();}
          function pick(s){s=clean(s);var m=s.match(/[A-Z0-9._%+-]+@[A-Z0-9.-]+\\.[A-Z]{2,}/i);return m?m[0]:'';}
          var selectors=['#mail','input#mail','input[type=email]','input[readonly]','.mailbox__email','[data-qa*=mail]','[class*=email]','[class*=mail]'];
          for(var i=0;i<selectors.length;i++){
            var nodes=document.querySelectorAll(selectors[i]);
            for(var j=0;j<nodes.length;j++){
              var n=nodes[j];
              var e=pick(n.value||n.textContent||n.getAttribute('value')||n.getAttribute('data-clipboard-text'));
              if(e)return e;
            }
          }
          return pick(document.body?document.body.innerText:'');
        })();
        """
    }

    func fillScript() -> String {
        """
        (function(data){
          function norm(s){return (s||'').toLowerCase();}
          function score(el,words){
            var s=norm([el.type,el.name,el.id,el.placeholder,el.autocomplete,el.getAttribute('aria-label')].join(' '));
            for(var i=0;i<words.length;i++){if(s.indexOf(words[i])>-1)return true;}
            return false;
          }
          function set(el,val){
            if(!el||!val)return;
            el.focus();
            var proto=el.tagName==='TEXTAREA'?HTMLTextAreaElement.prototype:(el.tagName==='SELECT'?HTMLSelectElement.prototype:HTMLInputElement.prototype);
            var desc=Object.getOwnPropertyDescriptor(proto,'value');
            if(desc&&desc.set){desc.set.call(el,val);}else{el.value=val;}
            el.dispatchEvent(new Event('input',{bubbles:true}));
            el.dispatchEvent(new Event('change',{bubbles:true}));
            el.dispatchEvent(new KeyboardEvent('keyup',{bubbles:true}));
            el.blur();
          }
          function setSelect(el,wanted){
            if(!el)return false;
            var target=norm(wanted);
            var opts=[].slice.call(el.options||[]);
            for(var i=0;i<opts.length;i++){
              var t=norm(opts[i].text),v=norm(opts[i].value);
              if(t===target||v===target||t.indexOf(target)>-1||v.indexOf(target)>-1){
                set(el,opts[i].value);
                return true;
              }
            }
            return false;
          }
          function pick(words,filter){
            for(var i=0;i<inputs.length;i++){
              var el=inputs[i];
              if((!filter||filter(el))&&score(el,words))return el;
            }
            return null;
          }
          function visible(el){
            var r=el.getBoundingClientRect();
            return !el.disabled&&!el.readOnly&&el.type!=='hidden'&&r.width>0&&r.height>0;
          }
          var inputs=[].slice.call(document.querySelectorAll('input,textarea,select')).filter(visible);
          var textInputs=inputs.filter(function(el){return el.tagName!=='SELECT'&&el.type!=='password';});
          var selects=inputs.filter(function(el){return el.tagName==='SELECT';});
          var passFields=inputs.filter(function(el){return el.type==='password'||score(el,['password','pass word','confirm password','confirm']);});
          var first=pick(['first name','firstname','first_name','fname','given']);
          var last=pick(['last name','lastname','last_name','lname','surname','family']);
          var mail=pick(['email','e-mail','mail','username','user name','login']);
          var phone=pick(['phone','mobile','telephone','cell']);
          var street=pick(['street','address line 1','address1','addr1','address']);
          var city=pick(['city','town']);
          var state=pick(['state','province','region']);
          var zip=pick(['zip','postal','postcode']);
          set(first||textInputs[0],data.firstName);
          set(last||textInputs[1],data.lastName);
          set(mail||textInputs[2],data.email);
          for(var p=0;p<passFields.length;p++){set(passFields[p],data.password);}
          set(phone||textInputs[3],data.phone);
          set(street||textInputs[4],data.street);
          set(city||textInputs[5],data.city);
          if(selects[0]){setSelect(selects[0],'United States')||setSelect(selects[0],'USA')||setSelect(selects[0],'US');}
          if(state&&state.tagName==='SELECT'){setSelect(state,data.state);}else if(selects[1]){setSelect(selects[1],data.state);}else{set(state||textInputs[6],data.state);}
          set(zip||textInputs[6]||textInputs[7],data.zip);
          return JSON.stringify({controls:inputs.length,text:textInputs.length,selects:selects.length,passwords:passFields.length});
        })(\(profile.asJavaScriptObject));
        """
    }
}

private enum Palette {
    static let background = UIColor(red: 7 / 255, green: 10 / 255, blue: 14 / 255, alpha: 1)
    static let toolbar = UIColor(red: 12 / 255, green: 19 / 255, blue: 31 / 255, alpha: 1)
    static let card = UIColor(red: 18 / 255, green: 27 / 255, blue: 43 / 255, alpha: 1)
    static let button = UIColor(red: 43 / 255, green: 58 / 255, blue: 85 / 255, alpha: 1)
    static let accent = UIColor(red: 39 / 255, green: 211 / 255, blue: 232 / 255, alpha: 1)
    static let secondaryText = UIColor(red: 174 / 255, green: 181 / 255, blue: 194 / 255, alpha: 1)
    static let mutedText = UIColor(red: 154 / 255, green: 163 / 255, blue: 180 / 255, alpha: 1)
    static let darkText = UIColor(red: 5 / 255, green: 10 / 255, blue: 16 / 255, alpha: 1)
}
