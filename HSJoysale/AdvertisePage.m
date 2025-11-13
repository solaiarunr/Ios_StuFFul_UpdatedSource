//
//  AdvertisePage.m
//  HSJoysale
//
//  Created by HTS-Product on 12/07/19.
//  Copyright © 2019 Hitasoft. All rights reserved.
//

#import "AdvertisePage.h"
#import "AdvertiseHistory.h"
#import "AddBannerPage.h"

@interface AdvertisePage ()

@end

@implementation AdvertisePage

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view from its nib.
    [delegate.tabViewControllerObj.tabBarController.bannerView_1 setHidden:YES];
    [self initialSetup];
    
}


-(void) viewWillAppear:(BOOL)animated{
    [self.tabBarController.tabBar setHidden:YES];
    [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
    [self setNeedsStatusBarAppearanceUpdate];
    [delegate.tabViewControllerObj.tabBarController.bannerView_1 setHidden:YES];
    if ([self.navigationController respondsToSelector:@selector(interactivePopGestureRecognizer)]) {
        self.navigationController.interactivePopGestureRecognizer.enabled = NO;
    }
    [self.navigationController setNavigationBarHidden:NO];
    [self barButtonFunction];
    [super viewWillAppear:YES];
}

#pragma mark - config initia set up
-(void)initialSetup{
    delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    [self configDesign];
    [self loadingIndicator];
    [self performSelectorOnMainThread:@selector(startLoadig) withObject:nil waitUntilDone:YES];

    [self getAdvertiseDetails];
}

#pragma mark - Navigation Items

-(void) barButtonFunction
{

    UIView * leftNaviNaviButtonView = [[UIView alloc] initWithFrame:CGRectMake(0, 0,delegate.windowWidth, 44)];
    [leftNaviNaviButtonView setBackgroundColor:[UIColor clearColor]];
    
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
    [backBtn setImage:[UIImage imageNamed:@"back_btn_login.png"] forState:UIControlStateNormal];
    [backBtn setImage:[UIImage imageNamed:@"back_btn_login.png"] forState:UIControlStateHighlighted];
    [backBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
    [backBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
    [backBtn addTarget:self action:@selector(backBtnClicked) forControlEvents:UIControlEventTouchUpInside];
    [leftNaviNaviButtonView addSubview:backBtn];
    
    UILabel * UserName = [[[UILabel alloc]init]autorelease];
    [UserName setText:[delegate.languageDict valueForKey:@"advertise"]];
    [UserName setTextColor:[UIColor blackColor]];
    [UserName setBackgroundColor:clearcolor];
    [UserName setFont:[UIFont fontWithName:appFontRegular size:20]];
    [UserName setFrame:CGRectMake(0,5,delegate.windowWidth,34)];
    [UserName setTextAlignment:NSTextAlignmentCenter];
    [leftNaviNaviButtonView addSubview:UserName];
    
    UIButton * moreBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [moreBtn setFrame:CGRectMake(delegate.windowWidth-45,12,30,20)];
    [moreBtn addTarget:self action:@selector(historyPage:) forControlEvents:UIControlEventTouchUpInside];
    [moreBtn setImage:[UIImage imageNamed:@"advertise_history.png"] forState:UIControlStateNormal];
    [moreBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
    [leftNaviNaviButtonView addSubview:moreBtn];
    
    [self.navigationItem setLeftBarButtonItems:[NSArray arrayWithObjects:negativeSpacer,[[[UIBarButtonItem alloc] initWithCustomView:leftNaviNaviButtonView]autorelease], nil]];
    [leftNaviNaviButtonView release];
}

#pragma mark ButtonAction
-(void) backBtnClicked{
    [self.navigationController popViewControllerAnimated:NO];
}

#pragma history page
-(void) historyPage:(id)sender{
    AdvertiseHistory * histObj = [[AdvertiseHistory alloc] init];
    [self.navigationController pushViewController:histObj animated:YES];
}

#pragma set design
-(void)configDesign{
    adImgView = [[UIImageView alloc] initWithFrame:CGRectMake(0, 0, delegate.windowWidth, 170)];
    [adImgView setContentMode:UIViewContentModeScaleAspectFill];
    adImgView.clipsToBounds = true;
    [self.view addSubview:adImgView];
    
    detailWebView = [[[WKWebView alloc] init] autorelease];
//    detailWebView.delegate = self;
    [detailWebView setFrame:CGRectMake(10, 170, delegate.windowWidth-20,delegate.windowHeight-290)];
    [detailWebView.scrollView setBounces:NO];
    [detailWebView.scrollView setBouncesZoom:NO];
    [self.view addSubview:detailWebView];
    
    UIView * bottomView = [[UIView alloc] init];
    if (is_iPhoneX) {
        [detailWebView setFrame:CGRectMake(10, 170, delegate.windowWidth-20,delegate.windowHeight-330)];
        bottomView.frame = CGRectMake(0,delegate.windowHeight-160,delegate.windowWidth,80);
    }else{
        bottomView.frame = CGRectMake(0,delegate.windowHeight-120,delegate.windowWidth,60);
    }
    bottomView.backgroundColor = whitecolor;
    
    UIButton * adBtn = [UIButton buttonWithType:UIButtonTypeCustom];

    [adBtn setFrame:CGRectMake(10,10,delegate.windowWidth-20,40)];
    [adBtn.titleLabel setFont:[UIFont fontWithName:appFontRegular size:20]];
    adBtn.layer.cornerRadius = 5.0f;
    adBtn.clipsToBounds = true;
    [adBtn.titleLabel setTextColor:whitecolor];
    [adBtn setBackgroundColor:AppThemeColor];
    [adBtn addTarget:self action:@selector(addBannerPage:) forControlEvents:UIControlEventTouchUpInside];
    [adBtn setTitle:[delegate.languageDict valueForKey:@"continue"] forState:UIControlStateNormal];
    [adBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
    [bottomView addSubview:adBtn];
    [self.view addSubview:bottomView];

    
}

#pragma banner page
-(void) addBannerPage:(id)sender{
    AddBannerPage * addObj = [[AddBannerPage alloc]initWithNibName:@"AddBannerPage" bundle:nil];

    [addObj setInfo:_infoDict];
    [self.navigationController pushViewController:addObj animated:YES];
}

-(void)getAdvertiseDetails{
    if ([delegate connectedToNetwork] == NO)
    {
        [delegate networkError];
    }
    else
    {
        dispatch_async(dispatch_get_main_queue(), ^{
            
            NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
            NSString *urlString = [NSString stringWithFormat:@"%@getadwithus",restSiteURL];
            NSURL *url = [NSURL URLWithString:urlString];
            NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]];
            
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
                    NSArray * resultArray = [[NSArray alloc] init];
                    resultArray = [responseDictionary valueForKey:@"result"];
                    NSLog(@"RESPONSE %@ ",responseDictionary);
                    if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
                    {
                        _infoDict = [[NSDictionary alloc] initWithDictionary:[resultArray objectAtIndex:0]];
                        NSLog(@"redirectinfo %@ ",[resultArray objectAtIndex:0]);

                        dispatch_async(dispatch_get_main_queue(), ^{

                        [adImgView sd_setImageWithURL:[NSURL URLWithString:[[resultArray objectAtIndex:0] valueForKey:@"ad_image"]]placeholderImage:[UIImage imageNamed:@"defaultuser"]];
                            NSString * htmlStr = [NSString stringWithFormat:@"<meta name=\"viewport\" content=\"initial-scale=1.0\" /> <div style=\"font-family: %@;text-align:justify;width:%f;word-wrap:break-word; font-size: %i\">%@</div>",
                             appFontRegular,delegate.windowWidth-30,
                             16,
                             [[resultArray objectAtIndex:0] valueForKey:@"ad_description"]];
                        [detailWebView loadHTMLString:htmlStr baseURL:nil];
                            });
                    }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                        [HSUtility adminDisable];
                    }
                }
                [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];

            }];
            [dataTask resume];
        });
    }
}

#pragma mark - Loading Progresswheel Initialize

-(void) loadingIndicator
{
    _multiColorLoader=[[BLMultiColorLoader alloc]init];
    _multiColorLoader.lineWidth = 4.0;
    _multiColorLoader.colorArray = [NSArray arrayWithObjects:AppThemeColor, nil];
    [_multiColorLoader setFrame:CGRectMake((delegate.windowWidth/2)-15, (delegate.windowHeight-150)/2, 30, 30)];
    [_multiColorLoader startAnimation];
    [_multiColorLoader setHidden:YES];
    [_multiColorLoader stopAnimation];
    [self.view addSubview:_multiColorLoader];
}
-(void) startLoadig{
    [_multiColorLoader setHidden:NO];
    [_multiColorLoader startAnimation];
}
-(void) stopLoading
{
    
    [_multiColorLoader setHidden:YES];
    [_multiColorLoader stopAnimation];
    
}
@end
