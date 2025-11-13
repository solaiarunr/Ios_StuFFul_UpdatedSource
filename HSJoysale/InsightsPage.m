//
//  InsightsPage.m
//  HSJoysale
//
//  Created by HTS-Product on 04/07/19.
//  Copyright © 2019 Hitasoft. All rights reserved.
//

#import "InsightsPage.h"
#import "JYGraphView.h"
#import "TYMProgressBarView.h"
#import "PDColoredProgressView.h"
#import "createPromotion.h"
#import "HelpDetailPage.h"

@interface InsightsPage ()
{
    JYGraphView *graphView;
    UIScrollView *scrlView;
    
}
@end

@implementation InsightsPage

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view from its nib.
    [delegate.tabViewControllerObj.tabBarController.bannerView_1 setHidden:YES];
    [self initialSetup];
    
}

-(void) viewWillAppear:(BOOL)animated
{
    [self.tabBarController.tabBar setHidden:YES];
    [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
    [delegate.tabViewControllerObj.tabBarController.bannerView_1 setHidden:YES];

    [self setNeedsStatusBarAppearanceUpdate];
    CAGradientLayer *gradientLayer = [CAGradientLayer layer];
        gradientLayer.frame = self.navigationController.navigationBar.bounds;
        gradientLayer.colors = @[ (__bridge id)[UIColor colorWithRed:29.0/255.0 green:191.0/255.0 blue:115.0/255.0 alpha:1.0].CGColor,
                                  (__bridge id)[UIColor colorWithRed:29.0/255.0 green:191.0/255.0 blue:115.0/255.0 alpha:1.0].CGColor ];
        gradientLayer.startPoint = CGPointMake(0.0, 0.5);
        gradientLayer.endPoint = CGPointMake(1.0, 0.5);
        UIGraphicsBeginImageContext(gradientLayer.bounds.size);
        [gradientLayer renderInContext:UIGraphicsGetCurrentContext()];
        UIImage *gradientImage = UIGraphicsGetImageFromCurrentImageContext();
        UIGraphicsEndImageContext();
    //         [self.navigationController.navigationBar setBottomBorderColor:[UIColor redColor] height:0.7];
        [self.navigationController.navigationBar setBackgroundImage:gradientImage forBarMetrics:UIBarMetricsDefault];
    if ([self.navigationController respondsToSelector:@selector(interactivePopGestureRecognizer)]) {
        self.navigationController.interactivePopGestureRecognizer.enabled = NO;
    }
    [self.navigationController setNavigationBarHidden:NO];
    [super viewWillAppear:YES];
}

-(void)initialSetup{
    
    delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    self.insightDict = [[NSDictionary alloc] init];
    [self barButtonFunction];
 
    [self configScrollView];
    [self getInsightDetails];
 

}
#pragma mark - Navigation Items

-(void) barButtonFunction
{
 
    UIView * leftNaviNaviButtonView = [[UIView alloc] initWithFrame:CGRectMake(0, 0,delegate.windowWidth, 44)];
    [leftNaviNaviButtonView setBackgroundColor:AppThemeColor];
   
    UIBarButtonItem * negativeSpacer = [[[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemFixedSpace target:nil action:nil]autorelease];
    if (isAboveiOSVersion7)
    {
        negativeSpacer.width = -20;
    }
    else
    {
        negativeSpacer.width = -10;
    }
    
    UIButton *backBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [backBtn setBackgroundColor:clearcolor];
    [backBtn setTag:1000];
    [backBtn setFrame:CGRectMake(0+[HSUtility adjustablePadding],2,45,40)];
    backBtn.imageEdgeInsets = UIEdgeInsetsMake(8, 0, 8, 0);
    [backBtn setImage:[UIImage imageNamed:@"back_btn.png"] forState:UIControlStateNormal];
    [backBtn setImage:[UIImage imageNamed:@"back_btn.png"] forState:UIControlStateHighlighted];
    [backBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
    [backBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
    [backBtn addTarget:self action:@selector(backBtnClicked) forControlEvents:UIControlEventTouchUpInside];
    [leftNaviNaviButtonView addSubview:backBtn];
    
    UILabel * UserName = [[[UILabel alloc]init]autorelease];
    [UserName setText:[delegate.languageDict valueForKey:@"insights"]];
    [UserName setTextColor:[UIColor whiteColor]];
    [UserName setBackgroundColor:clearcolor];
    [UserName setFont:[UIFont fontWithName:appFontRegular size:20]];
    [UserName setFrame:CGRectMake(0,5,delegate.windowWidth,34)];
    [UserName setTextAlignment:NSTextAlignmentCenter];
    [leftNaviNaviButtonView addSubview:UserName];
    
    UIButton * moreBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [moreBtn setFrame:CGRectMake(delegate.windowWidth-45,10,25,25)];
    [moreBtn addTarget:self action:@selector(MoreBtnPopupNew:) forControlEvents:UIControlEventTouchUpInside];
    [moreBtn setImage:[UIImage imageNamed:@"calender_white.png"] forState:UIControlStateNormal];
    [moreBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
    [leftNaviNaviButtonView addSubview:moreBtn];
    
    [self.navigationItem setLeftBarButtonItems:[NSArray arrayWithObjects:negativeSpacer,[[[UIBarButtonItem alloc] initWithCustomView:leftNaviNaviButtonView]autorelease], nil]];
    [leftNaviNaviButtonView release];
}
#pragma mark ButtonAction
-(void) backBtnClicked{
    [self.navigationController popViewControllerAnimated:YES];
}
#pragma mark reach btn tapped
-(void) reachBtnTapped{
    HelpDetailPage * tipObj = [[HelpDetailPage alloc] init];
    tipObj.viewType = @"insight";
    tipObj.tipsContent = [self.insightDict valueForKey:@"reach_tips"];
    [self.navigationController pushViewController:tipObj animated:TRUE];
}
#pragma more ButtonAction
-(void) MoreBtnPopupNew:(id)sender{
    NSLog(@"instign %@",self.insightDict);
    
    UIAlertController *actionSheet = [UIAlertController alertControllerWithTitle:nil message:nil preferredStyle:UIAlertControllerStyleActionSheet];
    [actionSheet addAction:[UIAlertAction actionWithTitle:[delegate.languageDict objectForKey:@"cancel"] style:UIAlertActionStyleCancel handler:^(UIAlertAction *action) {
    }]];
    
    [actionSheet addAction:[UIAlertAction actionWithTitle:[delegate.languageDict objectForKey:@"day"] style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
        [self configGraphView:[self.insightDict valueForKey:@"views_by_week"] type:@"day"];
    }]];
    [actionSheet addAction:[UIAlertAction actionWithTitle:[delegate.languageDict objectForKey:@"month"] style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
        [self configGraphView:[self.insightDict valueForKey:@"views_by_month"] type:@"month"];
    }]];
//    [actionSheet addAction:[UIAlertAction actionWithTitle:[delegate.languageDict objectForKey:@"year"] style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
//        [self configGraphView:[self.insightDict valueForKey:@"views_by_year"] type:@"year"];
//    }]];
    
    // Present action sheet.
    [self.navigationController presentViewController:actionSheet animated:YES completion:nil];
}


#pragma mark config scrollview
-(void)configScrollView{
    dispatch_async(dispatch_get_main_queue(), ^{
        
        scrlView = [[UIScrollView alloc] initWithFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight)];
        [scrlView setBackgroundColor:lineviewColor];
        
        [self.view addSubview:scrlView];
        //info view
        UIView * infoView = [[UIView alloc] initWithFrame:CGRectMake(0, delegate.windowWidth-100, delegate.windowWidth, 30)];
        infoView.backgroundColor = AppThemeColor;
        [scrlView addSubview:infoView];
        
        UIView * indicationView = [[UIView alloc] initWithFrame:CGRectMake(delegate.windowWidth-75, 2, 16, 16)];
        indicationView.backgroundColor = AppThemeColor;
        indicationView.layer.cornerRadius = 8.0f;
        indicationView.clipsToBounds = true;
        indicationView.layer.borderWidth = 2.0f;
        indicationView.layer.borderColor = whitecolor.CGColor;
        [infoView addSubview:indicationView];
        
        UILabel * infoLbl = [[UILabel alloc]initWithFrame:CGRectMake(delegate.windowWidth-90, 0, 80, 20)];
        [infoLbl setFont:[UIFont fontWithName:appFontRegular size:15]];
        [infoLbl setTextColor:[UIColor whiteColor]];
        [infoLbl setText:[delegate.languageDict valueForKey:@"views"]];
        [infoLbl setTextAlignment:NSTextAlignmentRight];
        [infoLbl setBackgroundColor:[UIColor clearColor]];
        [infoView addSubview:infoLbl];
        if ([delegate.languageSelected isEqualToString:@"Arabic"]) {
            indicationView.frame = CGRectMake(delegate.windowWidth-26, 2, 16, 16);
            infoLbl.frame = CGRectMake(52, 2, delegate.windowWidth-92, 16);
        }
        
        //popularity view
        UIView * popularityView = [[UIView alloc] initWithFrame:CGRectMake(0, infoView.frame.size.height+infoView.frame.origin.y, delegate.windowWidth, 60)];
        popularityView.backgroundColor = [UIColor colorWithRed:246.0/255.0 green:246.0/255.0 blue:246.0/255.0 alpha:1.0];
        [scrlView addSubview:popularityView];
        
        UIImageView * popularIcon = [[UIImageView alloc] initWithFrame:CGRectMake(10, 20, 30, 30)];
        popularIcon.image = [UIImage imageNamed:@"meteor.png"];
        popularIcon.contentMode =  UIViewContentModeScaleAspectFill;
        [popularityView addSubview:popularIcon];
        
        UILabel * popularLbl = [[UILabel alloc]initWithFrame:CGRectMake(50, 5, 200, 60)];
        [popularLbl setFont:[UIFont fontWithName:appFontBold size:18]];
        [popularLbl setTextColor:AppThemeColor];
        [popularLbl setTextAlignment:NSTextAlignmentLeft];
        [popularLbl setBackgroundColor:[UIColor clearColor]];
        [popularityView addSubview:popularLbl];
        
        UIButton * promoteBtn = [[UIButton alloc]initWithFrame:CGRectMake(delegate.windowWidth-120, 20, 110, 30)];
        [promoteBtn setTitle:[delegate.languageDict valueForKey:@"promote"] forState:UIControlStateNormal];
        [promoteBtn setBackgroundColor:whitecolor];
        [promoteBtn.titleLabel setFont:[UIFont fontWithName:appFontBold size:16]];
        [promoteBtn setTitleColor:headercolor forState:UIControlStateNormal];
        [promoteBtn.layer setCornerRadius:5.0];
        promoteBtn.clipsToBounds = true;
        NSString * popularity_level = [self.insightDict valueForKey:@"popularity_level"];
        if ([popularity_level isEqualToString:@"low"]){
            [popularLbl setText:[delegate.languageDict valueForKey:@"popularity_low"]];
        }else{
            [popularLbl setText:[delegate.languageDict valueForKey:@"popularity_high"]];
        }
        [promoteBtn addTarget:self action:@selector(promoteBtnTapped:) forControlEvents:UIControlEventTouchUpInside];
        [popularityView addSubview:promoteBtn];
        
        if ([delegate.languageSelected isEqualToString:@"Arabic"]) {
            [promoteBtn setFrame:CGRectMake(10, 15, 110, 30)];
            [popularLbl setFrame:CGRectMake(delegate.windowWidth-255, 0, 200, 60)];
            [popularIcon setFrame:CGRectMake(delegate.windowWidth-40, 15, 30, 30)];
            [popularLbl setTextAlignment:NSTextAlignmentRight];
        }
        
        if (self.promoted || !delegate.promotionModuleFlag) {
            
            [promoteBtn setTitle:[delegate.languageDict valueForKey:@"already_promoted"] forState:UIControlStateNormal];
            promoteBtn.userInteractionEnabled = FALSE;
            promoteBtn.frame = CGRectMake(delegate.windowWidth-170, 20, 160, 30);
            if ([delegate.languageSelected isEqualToString:@"Arabic"]) {
                [promoteBtn setFrame:CGRectMake(10, 20, 160, 30)];
            }
        }
        //count view
        UIView * countView = [[UIView alloc] initWithFrame:CGRectMake(0, popularityView.frame.size.height+popularityView.frame.origin.y+7, delegate.windowWidth, 80)];
        countView.backgroundColor = [UIColor whiteColor];
        [scrlView addSubview:countView];
        
        CGFloat countWidth = (delegate.windowWidth)/2;
        
        UILabel * uniqueViewLbl = [[UILabel alloc]initWithFrame:CGRectMake(0, 10, countWidth-1, 30)];
        [uniqueViewLbl setFont:[UIFont fontWithName:appFontRegular size:18]];
        [uniqueViewLbl setTextColor:headercolor];
        [uniqueViewLbl setText:[delegate.languageDict valueForKey:@"unique_views"]];
        [uniqueViewLbl setTextAlignment:NSTextAlignmentCenter];
        [uniqueViewLbl setBackgroundColor:[UIColor clearColor]];
        [countView addSubview:uniqueViewLbl];
        
        UILabel * uniqueCountLbl = [[UILabel alloc]initWithFrame:CGRectMake(0, 40, countWidth, 30)];
        [uniqueCountLbl setFont:[UIFont fontWithName:appFontRegular size:18]];
        [uniqueCountLbl setTextColor:headercolor];
        [uniqueCountLbl setText:[NSString stringWithFormat:@"%@",[self.insightDict valueForKey:@"unique_views"]]];
        [uniqueCountLbl setTextAlignment:NSTextAlignmentCenter];
        [uniqueCountLbl setBackgroundColor:[UIColor clearColor]];
        [countView addSubview:uniqueCountLbl];
        
        UILabel * separatorLbl = [[UILabel alloc]initWithFrame:CGRectMake(countWidth-1, 15, 2, 50)];
        [separatorLbl setBackgroundColor:lineviewColor];
        [countView addSubview:separatorLbl];
        
        UILabel * totalViewLbl = [[UILabel alloc]initWithFrame:CGRectMake(countWidth+1, 10, countWidth, 30)];
        [totalViewLbl setFont:[UIFont fontWithName:appFontRegular size:18]];
        [totalViewLbl setTextColor:headercolor];
        [totalViewLbl setText:[delegate.languageDict valueForKey:@"total_views"]];
        [totalViewLbl setTextAlignment:NSTextAlignmentCenter];
        [totalViewLbl setBackgroundColor:[UIColor clearColor]];
        [countView addSubview:totalViewLbl];
        
        UILabel * totalCountLbl = [[UILabel alloc]initWithFrame:CGRectMake(countWidth+1, 40, countWidth, 30)];
        [totalCountLbl setFont:[UIFont fontWithName:appFontRegular size:18]];
        [totalCountLbl setTextColor:headercolor];
        [totalCountLbl setText:[NSString stringWithFormat:@"%@",[self.insightDict valueForKey:@"total_views"]]];
        [totalCountLbl setTextAlignment:NSTextAlignmentCenter];
        [totalCountLbl setBackgroundColor:[UIColor clearColor]];
        [countView addSubview:totalCountLbl];
        
        //engagement view
        UIView * engagementView = [[UIView alloc] initWithFrame:CGRectMake(0, countView.frame.size.height+countView.frame.origin.y+7, delegate.windowWidth, 80)];
        engagementView.backgroundColor = [UIColor whiteColor];
        [scrlView addSubview:engagementView];
        
        UIImageView * engagementIcon = [[UIImageView alloc] initWithFrame:CGRectMake(10, 15, 50, 50)];
        engagementIcon.image = [UIImage imageNamed:@"engagement.png"];
        engagementIcon.contentMode =  UIViewContentModeScaleAspectFill;
        [engagementView addSubview:engagementIcon];
        
        UILabel * engagementStatusLbl = [[UILabel alloc] initWithFrame:CGRectMake(70, 12, 250, 30)];
        [engagementStatusLbl setFont:[UIFont fontWithName:appFontRegular size:18]];
        [engagementStatusLbl setTextColor:headercolor];
        NSString * engagement_status = [self.insightDict valueForKey:@"engagement_status"];
        if ([engagement_status isEqualToString:@"low"]){
            [engagementStatusLbl setText:[delegate.languageDict valueForKey:@"engagement_low"]];
        }else{
            [engagementStatusLbl setText:[delegate.languageDict valueForKey:@"engagement_high"]];
        }
        [engagementStatusLbl setTextAlignment:NSTextAlignmentLeft];
        [engagementStatusLbl setBackgroundColor:[UIColor clearColor]];
        [engagementView addSubview:engagementStatusLbl];
        
        UIButton * reachBtnClick = [UIButton buttonWithType:UIButtonTypeCustom];
        reachBtnClick.frame = CGRectMake(0, 0, delegate.windowWidth, 80);
        [reachBtnClick addTarget:self action:@selector(reachBtnTapped) forControlEvents:UIControlEventTouchUpInside];

        UIButton * reachBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        reachBtn.frame = CGRectMake(70, 38, 250, 30);
        [reachBtn.titleLabel setFont:[UIFont fontWithName:appFontRegular size:16]];
        [reachBtn setTitleColor:green_color forState:UIControlStateNormal];
        reachBtn.contentHorizontalAlignment = UIControlContentHorizontalAlignmentLeft;
        [reachBtn setTitle:[delegate.languageDict valueForKey:@"reach_more"] forState:UIControlStateNormal];
        [reachBtn addTarget:self action:@selector(reachBtnTapped) forControlEvents:UIControlEventTouchUpInside];
       
        if ([engagement_status isEqualToString:@"low"]){
                [engagementView addSubview:reachBtn];
            [engagementView addSubview:reachBtnClick];

        }
        
        if ([delegate.languageSelected isEqualToString:@"Arabic"]) {
            [engagementIcon setFrame:CGRectMake(delegate.windowWidth-60, 15, 50, 50)];
            [engagementStatusLbl setFrame:CGRectMake(10, 12, delegate.windowWidth-80, 30)];
            [engagementStatusLbl setTextAlignment:NSTextAlignmentRight];
            [reachBtn setFrame:CGRectMake(10, 38, delegate.windowWidth-80, 30)];
            reachBtn.contentHorizontalAlignment = UIControlContentHorizontalAlignmentRight;

        }
        //engagement details view
        UILabel * engagementTitleLbl = [[UILabel alloc] initWithFrame:CGRectMake(10, engagementView.frame.origin.y+engagementView.frame.size.height, delegate.windowWidth-20, 40)];
        [engagementTitleLbl setFont:[UIFont fontWithName:appFontRegular size:16]];
        [engagementTitleLbl setTextColor:headercolor];
        [engagementTitleLbl setText:[[delegate.languageDict valueForKey:@"engagements"]uppercaseString]];
        [engagementTitleLbl setTextAlignment:NSTextAlignmentLeft];
        [engagementTitleLbl setBackgroundColor:[UIColor clearColor]];
        [scrlView addSubview:engagementTitleLbl];
        
        UIView * engagementDetailsView = [[UIView alloc] init];
        if (delegate.exchangeModuleFlag) {
            engagementDetailsView.frame = CGRectMake(0, engagementTitleLbl.frame.size.height+engagementTitleLbl.frame.origin.y, delegate.windowWidth, 200);
        }else{
            engagementDetailsView.frame = CGRectMake(0, engagementTitleLbl.frame.size.height+engagementTitleLbl.frame.origin.y, delegate.windowWidth, 150);
        }
        engagementDetailsView.backgroundColor = [UIColor whiteColor];
        [scrlView addSubview:engagementDetailsView];
      
        
        UILabel * likesLbl = [[UILabel alloc] initWithFrame:CGRectMake(10, 0, 250, 49)];
        [likesLbl setFont:[UIFont fontWithName:appFontRegular size:16]];
        [likesLbl setTextColor:headercolor];
        [likesLbl setText:[delegate.languageDict valueForKey:@"likes"]];
        [likesLbl setTextAlignment:NSTextAlignmentLeft];
        [likesLbl setBackgroundColor:[UIColor clearColor]];
        [engagementDetailsView addSubview:likesLbl];
        
        UILabel * likesCountLbl = [[UILabel alloc] initWithFrame:CGRectMake(delegate.windowWidth-100, 0, 90, 49)];
        [likesCountLbl setFont:[UIFont fontWithName:appFontRegular size:16]];
        [likesCountLbl setTextColor:headercolor];
        [likesCountLbl setText:[NSString stringWithFormat:@"%@",[self.insightDict valueForKey:@"likes"]]];
        [likesCountLbl setTextAlignment:NSTextAlignmentRight];
        [likesCountLbl setBackgroundColor:[UIColor clearColor]];
        [engagementDetailsView addSubview:likesCountLbl];
        if ([delegate.languageSelected isEqualToString:@"Arabic"]) {
            [likesCountLbl setFrame:CGRectMake(10, 0, 250, 49)];
            [likesLbl setFrame:CGRectMake(delegate.windowWidth-100, 0, 90, 49)];
            [likesCountLbl setTextAlignment:NSTextAlignmentLeft];
            [likesLbl setTextAlignment:NSTextAlignmentRight];
            [engagementTitleLbl setTextAlignment:NSTextAlignmentRight];

        }
        
        UILabel * likesSepLbl = [[UILabel alloc]initWithFrame:CGRectMake(0, 49, delegate.windowWidth, 1)];
        [likesSepLbl setBackgroundColor:lineviewColor];
        [engagementDetailsView addSubview:likesSepLbl];
        
        UILabel * cmtsLbl = [[UILabel alloc] initWithFrame:CGRectMake(10, 50, 250, 49)];
        [cmtsLbl setFont:[UIFont fontWithName:appFontRegular size:16]];
        [cmtsLbl setTextColor:headercolor];
        [cmtsLbl setText:[delegate.languageDict valueForKey:@"comments"]];
        [cmtsLbl setTextAlignment:NSTextAlignmentLeft];
        [cmtsLbl setBackgroundColor:[UIColor clearColor]];
        [engagementDetailsView addSubview:cmtsLbl];
        
        UILabel * cmtsCountLbl = [[UILabel alloc] initWithFrame:CGRectMake(delegate.windowWidth-100, 50, 90, 49)];
        [cmtsCountLbl setFont:[UIFont fontWithName:appFontRegular size:16]];
        [cmtsCountLbl setTextColor:headercolor];
        [cmtsCountLbl setText:[NSString stringWithFormat:@"%@",[self.insightDict valueForKey:@"comments"]]];
        [cmtsCountLbl setTextAlignment:NSTextAlignmentRight];
        [cmtsCountLbl setBackgroundColor:[UIColor clearColor]];
        [engagementDetailsView addSubview:cmtsCountLbl];
        if ([delegate.languageSelected isEqualToString:@"Arabic"]) {
            [cmtsCountLbl setFrame:CGRectMake(10, 50, 250, 49)];
            [cmtsLbl setFrame:CGRectMake(delegate.windowWidth-100, 50, 90, 49)];
            [cmtsCountLbl setTextAlignment:NSTextAlignmentLeft];
            [cmtsLbl setTextAlignment:NSTextAlignmentRight];
        }
        UILabel * cmtsSepLbl = [[UILabel alloc]initWithFrame:CGRectMake(0, 99, delegate.windowWidth, 1)];
        [cmtsSepLbl setBackgroundColor:lineviewColor];
        [engagementDetailsView addSubview:cmtsSepLbl];
        
        UILabel * offerReqLbl = [[UILabel alloc] initWithFrame:CGRectMake(10, 100, 250, 49)];
        [offerReqLbl setFont:[UIFont fontWithName:appFontRegular size:16]];
        [offerReqLbl setTextColor:headercolor];
        [offerReqLbl setText:[delegate.languageDict valueForKey:@"offer_request"]];
        [offerReqLbl setTextAlignment:NSTextAlignmentLeft];
        [offerReqLbl setBackgroundColor:[UIColor clearColor]];
        [engagementDetailsView addSubview:offerReqLbl];
        
        UILabel * offerReqCountLbl = [[UILabel alloc] initWithFrame:CGRectMake(delegate.windowWidth-100, 100, 90, 49)];
        [offerReqCountLbl setFont:[UIFont fontWithName:appFontRegular size:16]];
        [offerReqCountLbl setTextColor:headercolor];
        [offerReqCountLbl setText:[NSString stringWithFormat:@"%@",[self.insightDict valueForKey:@"offer_request"]]];
        [offerReqCountLbl setTextAlignment:NSTextAlignmentRight];
        [offerReqCountLbl setBackgroundColor:[UIColor clearColor]];
        [engagementDetailsView addSubview:offerReqCountLbl];
        
        if ([delegate.languageSelected isEqualToString:@"Arabic"]) {
            [offerReqCountLbl setFrame:CGRectMake(10, 100, 250, 49)];
            [offerReqLbl setFrame:CGRectMake(delegate.windowWidth-260, 100, 250, 49)];
            [offerReqCountLbl setTextAlignment:NSTextAlignmentLeft];
            [offerReqLbl setTextAlignment:NSTextAlignmentRight];
        }
        
        UILabel * offerSepLbl = [[UILabel alloc]initWithFrame:CGRectMake(0, 149, delegate.windowWidth, 1)];
        [offerSepLbl setBackgroundColor:lineviewColor];
        [engagementDetailsView addSubview:offerSepLbl];
        
        
        UILabel * exchangeReqLbl = [[UILabel alloc] initWithFrame:CGRectMake(10, 150, 250, 49)];
        [exchangeReqLbl setFont:[UIFont fontWithName:appFontRegular size:16]];
        [exchangeReqLbl setTextColor:headercolor];
        [exchangeReqLbl setText:[delegate.languageDict valueForKey:@"exchange_request"]];
        [exchangeReqLbl setTextAlignment:NSTextAlignmentLeft];
        [exchangeReqLbl setBackgroundColor:[UIColor clearColor]];
        
        UILabel * exReqCountLbl = [[UILabel alloc] initWithFrame:CGRectMake(delegate.windowWidth-100, 150, 90, 49)];
        [exReqCountLbl setFont:[UIFont fontWithName:appFontRegular size:16]];
        [exReqCountLbl setTextColor:headercolor];
        [exReqCountLbl setText:[NSString stringWithFormat:@"%@",[self.insightDict valueForKey:@"exchange_request"]]];
        [exReqCountLbl setTextAlignment:NSTextAlignmentRight];
        [exReqCountLbl setBackgroundColor:[UIColor clearColor]];
    
        
        if ([delegate.languageSelected isEqualToString:@"Arabic"]) {
            [exReqCountLbl setFrame:CGRectMake(10, 150, 250, 49)];
            [exchangeReqLbl setFrame:CGRectMake(delegate.windowWidth-100, 150, 90, 49)];
            [exReqCountLbl setTextAlignment:NSTextAlignmentLeft];
            [exchangeReqLbl setTextAlignment:NSTextAlignmentRight];
        }
        
        UILabel * exSepLbl = [[UILabel alloc]initWithFrame:CGRectMake(0, 199, delegate.windowWidth, 1)];
        [exSepLbl setBackgroundColor:lineviewColor];
        if (delegate.exchangeModuleFlag) {
            [engagementDetailsView addSubview:exchangeReqLbl];
            [engagementDetailsView addSubview:exReqCountLbl];
            [engagementDetailsView addSubview:exSepLbl];
        }
        
        //city
        NSArray * visitedCity = [self.insightDict valueForKey:@"most_visitedcity"];
        if (visitedCity.count != 0) {
        
        UILabel * cityTitleLbl = [[UILabel alloc] initWithFrame:CGRectMake(10, engagementDetailsView.frame.origin.y+engagementDetailsView.frame.size.height, 250, 40)];
        [cityTitleLbl setFont:[UIFont fontWithName:appFontRegular size:16]];
        [cityTitleLbl setTextColor:headercolor];
        [cityTitleLbl setText:[[delegate.languageDict valueForKey:@"most_visited_city"]uppercaseString]];
        [cityTitleLbl setTextAlignment:NSTextAlignmentLeft];
        [cityTitleLbl setBackgroundColor:[UIColor clearColor]];
        [scrlView addSubview:cityTitleLbl];
        
        UILabel * cityCountLbl = [[UILabel alloc] initWithFrame:CGRectMake(delegate.windowWidth-110, engagementDetailsView.frame.origin.y+engagementDetailsView.frame.size.height, 100, 40)];
        [cityCountLbl setFont:[UIFont fontWithName:appFontRegular size:16]];
        [cityCountLbl setTextColor:headercolor];
        [cityCountLbl setText:[NSString stringWithFormat:@"%@",[self.insightDict valueForKey:@"total_visitedcity"]]];
        [cityCountLbl setTextAlignment:NSTextAlignmentRight];
        [cityCountLbl setBackgroundColor:[UIColor clearColor]];
        [scrlView addSubview:cityCountLbl];
            
            if ([delegate.languageSelected isEqualToString:@"Arabic"]) {
                [cityTitleLbl setFrame:CGRectMake(delegate.windowWidth-260, engagementDetailsView.frame.origin.y+engagementDetailsView.frame.size.height, 250, 40)];
                [cityTitleLbl setTextAlignment:NSTextAlignmentRight];
                [cityCountLbl setFrame:CGRectMake(10, engagementDetailsView.frame.origin.y+engagementDetailsView.frame.size.height, 100, 40)];
                [cityCountLbl setTextAlignment:NSTextAlignmentLeft];

            }
        
        
        NSArray * visitedCity = [self.insightDict valueForKey:@"most_visitedcity"];
        
        UIView * cityDetailsView = [[UIView alloc] initWithFrame:CGRectMake(0, cityTitleLbl.frame.size.height+cityTitleLbl.frame.origin.y, delegate.windowWidth, (visitedCity.count*65))];
        cityDetailsView.backgroundColor = [UIColor whiteColor];
        [scrlView addSubview:cityDetailsView];
        
        for (int i = 0;i<visitedCity.count;i++) {
            CGFloat topPadding = i*65;
            UILabel * countryNameLbl = [[UILabel alloc] initWithFrame:CGRectMake(10, topPadding+5, delegate.windowWidth-20, 30)];
            [countryNameLbl setFont:[UIFont fontWithName:appFontRegular size:16]];
            [countryNameLbl setTextColor:headercolor];
            [countryNameLbl setText:[[visitedCity objectAtIndex:i] valueForKey:@"city_name"]];
            [countryNameLbl setTextAlignment:NSTextAlignmentLeft];
            [countryNameLbl setBackgroundColor:[UIColor clearColor]];
            [cityDetailsView addSubview:countryNameLbl];
  
            PDColoredProgressView *progressView = [[PDColoredProgressView alloc] initWithProgressViewStyle: UIProgressViewStyleDefault];
            CGRect frame =CGRectMake(7, countryNameLbl.frame.size.height + countryNameLbl.frame.origin.y+2, delegate.windowWidth-80, 14);
            progressView.layer.cornerRadius = 7.0f;
            progressView.clipsToBounds = true;
            progressView.frame = frame;
            progressView.progressTintColor = AppThemeColor;
            progressView.trackTintColor = lineviewColor;
            CGFloat sliderValue = [[[visitedCity objectAtIndex:i] valueForKey:@"percentage"]floatValue]/100;
            [progressView setProgress:sliderValue];
            [cityDetailsView addSubview: progressView];
            
            
            // Set the progress
            UILabel * percentLbl = [[UILabel alloc] initWithFrame:CGRectMake(delegate.windowWidth-90, countryNameLbl.frame.size.height + countryNameLbl.frame.origin.y-3, 80, 24)];
            [percentLbl setFont:[UIFont fontWithName:appFontRegular size:16]];
            [percentLbl setTextColor:headercolor];
            
            [percentLbl setText:[NSString stringWithFormat:@"%@",[[visitedCity objectAtIndex:i] valueForKey:@"city_count"]]];
            [percentLbl setTextAlignment:NSTextAlignmentRight];
            [percentLbl setBackgroundColor:[UIColor clearColor]];
            [cityDetailsView addSubview:percentLbl];
            
            if ([delegate.languageSelected isEqualToString:@"Arabic"]) {
                [countryNameLbl setTextAlignment:NSTextAlignmentRight];
                [percentLbl setFrame:CGRectMake(10, countryNameLbl.frame.size.height + countryNameLbl.frame.origin.y-3, 80, 24)];
                [progressView setFrame:CGRectMake(70, countryNameLbl.frame.size.height + countryNameLbl.frame.origin.y+2, delegate.windowWidth-80, 14)];
                [progressView  setTransform:CGAffineTransformMakeScale(-1, 1)];

                [percentLbl setTextAlignment:NSTextAlignmentLeft];
            }
            UILabel * countrySepLbl = [[UILabel alloc]initWithFrame:CGRectMake(0, topPadding-1, delegate.windowWidth, 1)];
            [countrySepLbl setBackgroundColor:lineviewColor];
            [cityDetailsView addSubview:countrySepLbl];
        }
            [scrlView setContentSize:CGSizeMake(delegate.windowWidth, cityDetailsView.frame.size.height+cityDetailsView.frame.origin.y+100)];
        }else{
            [scrlView setContentSize:CGSizeMake(delegate.windowWidth, engagementDetailsView.frame.origin.y+engagementDetailsView.frame.size.height+100)];
        }
        [scrlView setScrollEnabled:TRUE];

      
    });
}


#pragma Graph

-(void)configGraphView:(NSArray *)records type:(NSString *)type{
    dispatch_async(dispatch_get_main_queue(), ^{
    
        graphView = [[JYGraphView alloc] initWithFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowWidth-100)];
        graphView.backgroundColor = AppThemeColor;
        // Set the data for the graph
        NSMutableArray * views  = [[NSMutableArray alloc] init];
        NSMutableArray * duration  = [[NSMutableArray alloc] init];
        
        for(NSDictionary * record in records){
            [views addObject:[record valueForKey:@"views"]];
            
            if ([type isEqualToString:@"day"]) {
                [duration addObject:[self convertLocal:[record valueForKey:@"duration"] format:@"MMM dd"]];
                
            }else if([type isEqualToString:@"month"]){
                [duration addObject:[self convertLocal:[record valueForKey:@"duration"] format:@"MMM"]];
            }else{
                [duration addObject:[self convertLocal:[record valueForKey:@"duration"] format:@"yyyy"]];
            }
        }
        graphView.graphData = views;
        graphView.graphDataLabels = duration;
        graphView.graphWidth = delegate.windowWidth;
        graphView.useCurvedLine = true;
        // Set the xAxis labels (optional)
        graphView.labelFont = [UIFont fontWithName:appFontBold size:12];
        graphView.labelFontColor = [UIColor whiteColor];
        graphView.backgroundViewColor = AppThemeColor;
        graphView.barColor = AppThemeColor;
        graphView.strokeColor = whitecolor;
        graphView.pointFillColor = AppThemeColor;
        [scrlView addSubview:graphView];
    });
}

-(NSString *)convertLocal:(NSString *)strDate format:(NSString *)format
{
    NSDateFormatter *dtFormat = [[NSDateFormatter alloc] init];
    [dtFormat setDateFormat:@"yyyy-MM-dd'T'HH:mm:ss.SSSZ"];
    [dtFormat setTimeZone:[NSTimeZone timeZoneWithAbbreviation:@"UTC"]];
    NSDate *aDate = [dtFormat dateFromString:strDate];
    
    [dtFormat setDateFormat:format];
    [dtFormat setTimeZone:[NSTimeZone systemTimeZone]];
    
    return [dtFormat stringFromDate:aDate];
}
//promote btn tapped
-(void)promoteBtnTapped:(id)sender{
    NSMutableArray * productDetailArray = [[[NSMutableArray alloc] init] autorelease];
    [productDetailArray addObject:_item_id];
    [productDetailArray addObject:[delegate attributestringtostring:[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"item_title"]]];
    if([[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"photos"] count]==0){
        [productDetailArray addObject:@""];
    }else{
        [productDetailArray addObject:[[[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"photos"] objectAtIndex:0] objectForKey:@"item_url_main_350"]];
    }
    
    createPromotion * pageObj = [[createPromotion alloc]initWithNibName:@"createPromotion" bundle:nil];
    [pageObj loadproductHeaderValues:productDetailArray];
    [self.navigationController pushViewController:pageObj animated:YES];
    [pageObj release];
}

//get details from server
-(void)getInsightDetails{
    if ([delegate connectedToNetwork] == NO)
    {
        [delegate networkError];
    }
    else
    {
        dispatch_async(dispatch_get_main_queue(), ^{
            NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
            NSString *urlString = [NSString stringWithFormat:@"%@getinsights",restSiteURL];
            NSURL *url = [NSURL URLWithString:urlString];
            NSString *userUpdate =[NSString stringWithFormat:@"%@&product_id=%@&user_id=%@",restAuth,_item_id,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]];
            
            //create the Method "GET" or "POST"
            [urlRequest setHTTPMethod:@"POST"];
            [urlRequest setURL:url];
            //Convert the String to Data
            NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];
            
            //Apply the data to the body
            [urlRequest setHTTPBody:data1];
            
            NSURLSession *session = [NSURLSession sharedSession];
            NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
                if(data!=nil){
                    NSError *parseError = nil;
                    NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
                    NSLog(@"RESPONSE %@",responseDictionary);
                    if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
                    {
                        self.insightDict = responseDictionary;
                        [self configScrollView];
                        [self configGraphView:[responseDictionary valueForKey:@"views_by_week"] type:@"day"];

                        
                    }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                        [HSUtility adminDisable];
                    }
                }
                
            }];
            [dataTask resume];
        });
    }
}
@end
