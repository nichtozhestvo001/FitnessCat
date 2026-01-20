//
//  OnboardingSlidesViewController.swift
//  fitcat
//
//  Created by Stepan Bondarenko on 23.11.2025.
//

import UIKit

struct OnboardingSlide {
    let title: String
    let description: String
    let primaryButtonTitle: String
    let showSkipButton: Bool
}

class OnboardingSlidesViewController: UIViewController {
    
    private let slides: [OnboardingSlide] = [
        OnboardingSlide(
            title: "Привет! Я твой кот-тренер 🐱",
            description: "Я помогу тебе похудеть, набрать форму или просто стать активнее.",
            primaryButtonTitle: "Поехали",
            showSkipButton: true
        ),
        OnboardingSlide(
            title: "Персональные тренировки",
            description: "Я подберу тебе упражнения по твоим целям и уровню подготовки.",
            primaryButtonTitle: "Дальше",
            showSkipButton: false
        ),
        OnboardingSlide(
            title: "Питание под твои цели",
            description: "Готовые блюда и продукты для похудения, набора массы и здоровья.",
            primaryButtonTitle: "Дальше",
            showSkipButton: false
        ),
        OnboardingSlide(
            title: "Я прослежу за твоим прогрессом",
            description: "Стрики, календарь и мои напоминания помогут не бросить начатое.",
            primaryButtonTitle: "Заполнить данные",
            showSkipButton: false
        )
    ]
    
    private var currentSlideIndex = 0
    
    private let scrollView: UIScrollView = {
        let sv = UIScrollView()
        sv.isPagingEnabled = true
        sv.showsHorizontalScrollIndicator = false
        sv.isScrollEnabled = false // Отключаем свайп, только кнопки
        sv.translatesAutoresizingMaskIntoConstraints = false
        return sv
    }()
    
    private let contentView = UIView()
    private var slideViews: [UIView] = []
    private var primaryButtons: [PrimaryButton] = []
    private var secondaryButtons: [SecondaryButton] = []
    
    private let pageControl: UIPageControl = {
        let pc = UIPageControl()
        pc.currentPageIndicatorTintColor = DesignSystem.Colors.accentPrimary
        pc.pageIndicatorTintColor = DesignSystem.Colors.textDisabled
        pc.translatesAutoresizingMaskIntoConstraints = false
        return pc
    }()
    
    private let buttonsContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = .clear
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let currentPrimaryButton: PrimaryButton = {
        let btn = PrimaryButton()
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()
    
    private let currentSecondaryButton: SecondaryButton = {
        let btn = SecondaryButton()
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupSlides()
    }
    
    private func setupUI() {
        view.backgroundColor = DesignSystem.Colors.backgroundMain
        
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        view.addSubview(buttonsContainerView)
        view.addSubview(pageControl)
        
        buttonsContainerView.addSubview(currentPrimaryButton)
        buttonsContainerView.addSubview(currentSecondaryButton)
        
        currentPrimaryButton.addTarget(self, action: #selector(primaryButtonTapped), for: .touchUpInside)
        currentSecondaryButton.addTarget(self, action: #selector(secondaryButtonTapped), for: .touchUpInside)
        
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            
            buttonsContainerView.topAnchor.constraint(equalTo: view.topAnchor),
            buttonsContainerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            buttonsContainerView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            buttonsContainerView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            currentPrimaryButton.leadingAnchor.constraint(equalTo: buttonsContainerView.leadingAnchor, constant: 20),
            currentPrimaryButton.trailingAnchor.constraint(equalTo: buttonsContainerView.trailingAnchor, constant: -20),
            currentPrimaryButton.bottomAnchor.constraint(equalTo: currentSecondaryButton.topAnchor, constant: -12),
            
            currentSecondaryButton.leadingAnchor.constraint(equalTo: buttonsContainerView.leadingAnchor, constant: 20),
            currentSecondaryButton.trailingAnchor.constraint(equalTo: buttonsContainerView.trailingAnchor, constant: -20),
            currentSecondaryButton.bottomAnchor.constraint(equalTo: buttonsContainerView.safeAreaLayoutGuide.bottomAnchor, constant: -28),
            
            pageControl.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            pageControl.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -140)
        ])
        
        pageControl.numberOfPages = slides.count
        pageControl.currentPage = 0
        
        updateButtonsForCurrentSlide()
    }
    
    private func setupSlides() {
        contentView.translatesAutoresizingMaskIntoConstraints = false
        
        var previousSlide: UIView?
        
        for (index, slide) in slides.enumerated() {
            let slideView = createSlideView(for: slide, index: index)
            contentView.addSubview(slideView)
            slideViews.append(slideView)
            
            NSLayoutConstraint.activate([
                slideView.topAnchor.constraint(equalTo: view.topAnchor),
                slideView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
                slideView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
                slideView.heightAnchor.constraint(equalTo: view.heightAnchor)
            ])
            
            if let previous = previousSlide {
                slideView.leadingAnchor.constraint(equalTo: previous.trailingAnchor).isActive = true
            } else {
                slideView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor).isActive = true
            }
            
            previousSlide = slideView
        }
        
        if let lastSlide = slideViews.last {
            lastSlide.trailingAnchor.constraint(equalTo: contentView.trailingAnchor).isActive = true
        }
    }
    
    private func createSlideView(for slide: OnboardingSlide, index: Int) -> UIView {
        let containerView = UIView()
        containerView.translatesAutoresizingMaskIntoConstraints = false
        
        // Градиентная карточка
        let gradientView = GradientView()
        gradientView.layer.cornerRadius = 22
        gradientView.clipsToBounds = true
        gradientView.translatesAutoresizingMaskIntoConstraints = false
        containerView.addSubview(gradientView)
        
        // Котик (эмодзи или иконка)
        let catLabel = UILabel()
        catLabel.text = "🐱"
        catLabel.font = UIFont.systemFont(ofSize: 80)
        catLabel.textAlignment = .center
        catLabel.translatesAutoresizingMaskIntoConstraints = false
        gradientView.addSubview(catLabel)
        
        // Заголовок
        let titleLabel = UILabel()
        titleLabel.text = slide.title
        titleLabel.font = DesignSystem.Typography.title1()
        titleLabel.textColor = DesignSystem.Colors.textPrimary
        titleLabel.textAlignment = .center
        titleLabel.numberOfLines = 0
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        gradientView.addSubview(titleLabel)
        
        // Нижняя часть с текстом и кнопками
        let bottomView = UIView()
        bottomView.backgroundColor = DesignSystem.Colors.backgroundMain
        bottomView.translatesAutoresizingMaskIntoConstraints = false
        containerView.addSubview(bottomView)
        
        // Описание
        let descriptionLabel = UILabel()
        descriptionLabel.text = slide.description
        descriptionLabel.font = DesignSystem.Typography.body()
        descriptionLabel.textColor = DesignSystem.Colors.textSecondary
        descriptionLabel.textAlignment = .center
        descriptionLabel.numberOfLines = 0
        descriptionLabel.translatesAutoresizingMaskIntoConstraints = false
        bottomView.addSubview(descriptionLabel)
        
        // Заглушка для места кнопок (чтобы контент не перекрывался)
        let spacerView = UIView()
        spacerView.translatesAutoresizingMaskIntoConstraints = false
        bottomView.addSubview(spacerView)
        
        NSLayoutConstraint.activate([
            gradientView.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 100),
            gradientView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            gradientView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),
            gradientView.heightAnchor.constraint(equalToConstant: 300),
            
            catLabel.centerXAnchor.constraint(equalTo: gradientView.centerXAnchor),
            catLabel.topAnchor.constraint(equalTo: gradientView.topAnchor, constant: 80),
            
            titleLabel.topAnchor.constraint(equalTo: catLabel.bottomAnchor, constant: 16),
            titleLabel.leadingAnchor.constraint(equalTo: gradientView.leadingAnchor, constant: 20),
            titleLabel.trailingAnchor.constraint(equalTo: gradientView.trailingAnchor, constant: -20),
            titleLabel.bottomAnchor.constraint(lessThanOrEqualTo: gradientView.bottomAnchor, constant: -20),
            
            bottomView.topAnchor.constraint(equalTo: gradientView.bottomAnchor, constant: 20),
            bottomView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
            bottomView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor),
            bottomView.bottomAnchor.constraint(equalTo: containerView.bottomAnchor),
            
            descriptionLabel.topAnchor.constraint(equalTo: bottomView.topAnchor, constant: 40),
            descriptionLabel.leadingAnchor.constraint(equalTo: bottomView.leadingAnchor, constant: 30),
            descriptionLabel.trailingAnchor.constraint(equalTo: bottomView.trailingAnchor, constant: -30),
            descriptionLabel.bottomAnchor.constraint(lessThanOrEqualTo: spacerView.topAnchor, constant: -20),
            
            spacerView.leadingAnchor.constraint(equalTo: bottomView.leadingAnchor),
            spacerView.trailingAnchor.constraint(equalTo: bottomView.trailingAnchor),
            spacerView.bottomAnchor.constraint(equalTo: bottomView.bottomAnchor),
            spacerView.heightAnchor.constraint(equalToConstant: 120) // Место для кнопок
        ])
        
        return containerView
    }
    
    private func updateButtonsForCurrentSlide() {
        let slide = slides[currentSlideIndex]
        
        currentPrimaryButton.setTitle(slide.primaryButtonTitle, for: .normal)
        
        if currentSlideIndex == 0 && slide.showSkipButton {
            currentSecondaryButton.setTitle("Пропустить", for: .normal)
            currentSecondaryButton.isHidden = false
        } else if currentSlideIndex > 0 {
            currentSecondaryButton.setTitle("Назад", for: .normal)
            currentSecondaryButton.isHidden = false
        } else {
            currentSecondaryButton.isHidden = true
        }
    }
    
    @objc private func primaryButtonTapped() {
        if currentSlideIndex == slides.count - 1 {
            // Последний слайд - переход к вводу данных
            let dataInputVC = OnboardingDataInputViewController()
            navigationController?.setViewControllers([dataInputVC], animated: true)
        } else {
            // Переход к следующему слайду
            currentSlideIndex += 1
            let offset = CGFloat(currentSlideIndex) * scrollView.frame.width
            scrollView.setContentOffset(CGPoint(x: offset, y: 0), animated: true)
            pageControl.currentPage = currentSlideIndex
            updateButtonsForCurrentSlide()
        }
    }
    
    @objc private func secondaryButtonTapped() {
        let slide = slides[currentSlideIndex]
        
        if currentSlideIndex == 0 && slide.showSkipButton {
            // Пропустить
            let dataInputVC = OnboardingDataInputViewController()
            navigationController?.setViewControllers([dataInputVC], animated: true)
        } else if currentSlideIndex > 0 {
            // Назад
            currentSlideIndex -= 1
            let offset = CGFloat(currentSlideIndex) * scrollView.frame.width
            scrollView.setContentOffset(CGPoint(x: offset, y: 0), animated: true)
            pageControl.currentPage = currentSlideIndex
            updateButtonsForCurrentSlide()
        }
    }
}


