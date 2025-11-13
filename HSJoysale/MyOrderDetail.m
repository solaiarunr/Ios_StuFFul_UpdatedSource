//
//  MyOrderDetail.m
//  HSJoysale
//
//  Created by HiatsoftMac1 on 19/09/16.
//  Copyright © 2016 Hitasoft. All rights reserved.
//

#import "MyOrderDetail.h"
#import "shippingDetail.h"
#import "MessageDetailPage.h"
#import "WriteReviewPage.h"
@interface MyOrderDetail ()

#define opwhitecolor [UIColor colorWithRed:255.0/255.0 green:255.0/255.0 blue:255.0/255.0 alpha:0.9]

@end

@implementation MyOrderDetail

- (void)viewDidLoad {
    
    //Initialization
    
    delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    
    //Appearance
    
    [self.tabBarController.tabBar setHidden:YES];
    [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
    [delegate.tabViewControllerObj.tabBarController.bannerView_1 setHidden:YES];

    [self.navigationController setNavigationBarHidden:NO];

    
    statusBarView = [UIView new];
    [statusBarView setFrame:CGRectMake(0, -64, delegate.windowWidth, 20)];
    if(is_iPhoneX)
    {
        [statusBarView setFrame:CGRectMake(0, -145, delegate.windowWidth, 44)];

    }
    [statusBarView setBackgroundColor:AppThemeColor];
    [self.view addSubview:statusBarView];
    //Properties
    

    [MainView setFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight-64)];
    [orderDetailTableview reloadData];
    [orderDetailTableview setBackgroundColor:BackGroundColor];
    [backBtn setEnabled:YES];
    
    UILabel *viewlabel = [[UILabel alloc] init];
    [viewlabel setFrame:CGRectMake(0, 0,delegate.windowWidth, 1)];
    [viewlabel setBackgroundColor:lineviewColor];
    [footerView addSubview:viewlabel];
    if (is_iPhoneX) {
        footerView.frame = CGRectMake(0, delegate.windowHeight-160, delegate.windowWidth, 80);
        chatsellerBtn.frame = CGRectMake(10, 10, delegate.windowWidth-20, 40);

        [MainView addSubview:footerView];
    }
    
    chatsellerBtn.titleLabel.font = ButtonFont;
    [chatsellerBtn.layer setCornerRadius:2];
    [chatsellerBtn.layer setMasksToBounds:YES];
    [chatsellerBtn setTitle:[delegate.languageDict objectForKey:@"chatwithseller"] forState:UIControlStateNormal];
    [chatsellerBtn setBackgroundColor:AppThemeColor];

    status = @"";
    //Fuction call
    [self barButtonFunction];
    [self loadingIndicator];
    [orderDetailTableview reloadData];
    [super viewDidLoad];
}
#pragma mark - for backNavigation
- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldBeRequiredToFailByGestureRecognizer:(UIGestureRecognizer *)otherGestureRecognizer
{
    return YES;
}
- (UIStatusBarStyle)preferredStatusBarStyle
{
    
    return UIStatusBarStyleDefault;
}
-(void) viewWillAppear:(BOOL)animated
{
    [self setNeedsStatusBarAppearanceUpdate];
    [orderDetailTableview reloadData];
    //Appearance
    [self.tabBarController.tabBar setHidden:YES];
    [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
    [delegate.tabViewControllerObj.tabBarController.bannerView_1 setHidden:YES];

    [self.navigationController setNavigationBarHidden:NO];
    [MainView setFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight-64)];
    if (is_iPhoneX) {
        [orderDetailTableview setFrame:CGRectMake(0, 0, delegate.windowWidth, MainView.frame.size.height-95)];
    }else{
        [orderDetailTableview setFrame:CGRectMake(0, 0, delegate.windowWidth, MainView.frame.size.height-55)];
    }
    [backBtn setEnabled:YES];

}

#pragma mark - Navigation Items

-(void) barButtonFunction
{
    UIView * leftNaviNaviButtonView = [[UIView alloc] initWithFrame:CGRectMake(0, 0,delegate.windowWidth, 44)];
    [leftNaviNaviButtonView setBackgroundColor:whitecolor];
    
    UIBarButtonItem * negativeSpacer = [[[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemFixedSpace target:nil action:nil]autorelease];
    if (isAboveiOSVersion7)
    {
        negativeSpacer.width = -20;
    }
    else
    {
        negativeSpacer.width = -10;
    }
    backBtn = [UIButton buttonWithType:UIButtonTypeCustom];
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
    
    UIImageView * orderImg = [[[UIImageView alloc] init] autorelease];
    [orderImg setBackgroundColor:clearcolor];
    [orderImg sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",[[[orderDetailArray objectAtIndex:0] objectForKey:@"orderitems"] objectForKey:@"seller_img"]]] placeholderImage:[UIImage imageNamed:@"defaultuser"]];
    [orderImg setFrame:CGRectMake(45+[HSUtility adjustablePadding], 0, 40, 40)];
    [orderImg setContentMode:UIViewContentModeScaleAspectFill];
    orderImg.layer.masksToBounds=YES;
    orderImg.layer.cornerRadius=20;
    [leftNaviNaviButtonView addSubview:orderImg];
    
    UILabel * itemnamelbl = [[[UILabel alloc]init]autorelease];
    [itemnamelbl setText:[[[orderDetailArray objectAtIndex:0] objectForKey:@"orderitems"] objectForKey:@"seller_name"]];
    [itemnamelbl setTextColor:BlackTextColor];
    [itemnamelbl setBackgroundColor:clearcolor];
    [itemnamelbl setFont:[UIFont fontWithName:appFontRegular size:20]];
    [itemnamelbl setFrame:CGRectMake(95+[HSUtility adjustablePadding],5,delegate.windowWidth-200,34)];
    [itemnamelbl setTextAlignment:NSTextAlignmentLeft];
    [leftNaviNaviButtonView addSubview:itemnamelbl];
    
    
    UIButton * moreBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [moreBtn setFrame:CGRectMake(delegate.windowWidth-45,12,30,20)];
    [moreBtn addTarget:self action:@selector(MoreBtnPopupNew:) forControlEvents:UIControlEventTouchUpInside];
    [moreBtn setImage:[UIImage imageNamed:@"option_black.png"] forState:UIControlStateNormal];
    [moreBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
    if(![[[orderDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"cancelled"]){
        if([[[orderDetailArray objectAtIndex:0] objectForKey:@"cancel"] isEqualToString:@"true"] || [[[orderDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"shipped"] || [[[orderDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"delivered"] || [[[orderDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"claimed"] || [[[orderDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"paid"]){
            [leftNaviNaviButtonView addSubview:moreBtn];
            
        }else{
//            [cancelorderBtn setFrame:CGRectMake(10, delegate.windowHeight-150, delegate.windowWidth-20, 0)];
        }
    }
    
    UIButton * printBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [printBtn setBackgroundColor:clearcolor];
    [printBtn setTag:1000];
    [printBtn setFrame:CGRectMake(delegate.windowWidth-90+[HSUtility adjustablePadding],10,40,25)];
//    printBtn.imageEdgeInsets = UIEdgeInsetsMake(8, 0, 8, 0);
    [printBtn setImage:[UIImage imageNamed:@"print.png"] forState:UIControlStateNormal];
    [printBtn setImage:[UIImage imageNamed:@"print.png"] forState:UIControlStateHighlighted];
    [printBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
    [printBtn addTarget:self action:@selector(searchPageTapped) forControlEvents:UIControlEventTouchUpInside];
//    [leftNaviNaviButtonView addSubview:printBtn];

/*    if([delegate.languageSelected isEqualToString:@"Arabic"]){
        if(![[[orderDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"cancelled"]){
            if([[[orderDetailArray objectAtIndex:0] objectForKey:@"cancel"] isEqualToString:@"true"] || [[[orderDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"shipped"] || [[[orderDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"delivered"] || [[[orderDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"claimed"] || [[[orderDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"paid"]){
                [itemnamelbl setTextAlignment:NSTextAlignmentRight];
                
                [printBtn setFrame:CGRectMake(delegate.windowWidth-85+[HSUtility adjustablePadding],10,40,25)];
                [orderImg setFrame:CGRectMake(delegate.windowWidth-90+[HSUtility adjustablePadding], 0, 40, 40)];
                [itemnamelbl setFrame:CGRectMake(55+[HSUtility adjustablePadding],5,delegate.windowWidth-155,34)];
                [moreBtn setFrame:CGRectMake(delegate.windowWidth-45+[HSUtility adjustablePadding],10,40,25)];
            }else{
                [itemnamelbl setTextAlignment:NSTextAlignmentRight];
                [printBtn setFrame:CGRectMake(delegate.windowWidth-45+[HSUtility adjustablePadding],10,40,25)];
                [orderImg setFrame:CGRectMake(delegate.windowWidth-90+[HSUtility adjustablePadding], 0, 40, 40)];
                [itemnamelbl setFrame:CGRectMake(55+[HSUtility adjustablePadding],5,delegate.windowWidth-155,34)];
            }
        }else{
            [itemnamelbl setTextAlignment:NSTextAlignmentRight];
            [orderImg setFrame:CGRectMake(delegate.windowWidth-90+[HSUtility adjustablePadding], 0, 40, 40)];
            [itemnamelbl setFrame:CGRectMake(55+[HSUtility adjustablePadding],5,delegate.windowWidth-155,34)];
            [printBtn setFrame:CGRectMake(delegate.windowWidth-45+[HSUtility adjustablePadding],10,40,25)];

        }
    }*/
    
    [self.navigationItem setLeftBarButtonItems:[NSArray arrayWithObjects:negativeSpacer,[[[UIBarButtonItem alloc] initWithCustomView:leftNaviNaviButtonView]autorelease], nil]];
    [leftNaviNaviButtonView release];
}
-(void) searchPageTapped
{
    UIGraphicsBeginImageContext(self.view.bounds.size);
    
    [self.view.layer renderInContext:UIGraphicsGetCurrentContext()];
    
    UIImage *screenShot = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    UIImageView *pickImage = [[UIImageView alloc]init];
    [pickImage setImage:screenShot];
    
    [self createPDFfromUIView:pickImage saveToDocumentsWithFileName:@"Print"];
    
    
    NSString *path = [[NSBundle mainBundle] pathForResource:@"page-0" ofType:@"jpg"];
    
    //    UIImage *image = _imageView.image;
    
    NSData *dataFromPath = [NSData dataWithData:UIImagePNGRepresentation([self imageWithView:orderDetailTableview])];
    UIPrintInteractionController *printController = [UIPrintInteractionController sharedPrintController];
    
    if(printController && [UIPrintInteractionController canPrintData:dataFromPath]) {
        printController.delegate = self;
        
        UIPrintInfo *printInfo = [UIPrintInfo printInfo];
        printInfo.outputType = UIPrintInfoOutputGeneral;
        printInfo.jobName = [path lastPathComponent];
        printInfo.duplex = UIPrintInfoDuplexLongEdge;
        
        printController.printInfo = printInfo;
        printController.showsPageRange = YES;
        printController.printingItem = dataFromPath;
        void (^completionHandler)(UIPrintInteractionController *, BOOL, NSError *) = ^(UIPrintInteractionController *printController, BOOL completed, NSError *error) {
            if (!completed && error) {
                NSLog(@"FAILED! due to error in domain %@ with error code %ld", error.domain, (long)error.code);
            }
        };
//        [self.navigationController pushViewController:messageDetailPageObj animated:YES];
[printController presentAnimated:NO completionHandler:completionHandler];
//        [printController presentFromRect:CGRectMake(225,0,90,44) inView:self.view animated:YES completionHandler:completionHandler];
    } else {
        NSLog(@"Your device is not configured for printing");
    }
}
- (UIImage *) imageWithView:(UIView *)view
{
    [orderDetailTableview reloadData];
    CGRect frame = orderDetailTableview.frame;
    frame.size.height = orderDetailTableview.contentSize.height;
    orderDetailTableview.frame = frame;
    
    UIGraphicsBeginImageContext(orderDetailTableview.bounds.size);
    [orderDetailTableview.layer renderInContext:UIGraphicsGetCurrentContext()];
    
    UIImage *saveImage = UIGraphicsGetImageFromCurrentImageContext();
    
    UIGraphicsEndImageContext();
    
    return saveImage;
}

-(NSString*)createPDFfromUIView:(UIView*)aView saveToDocumentsWithFileName:(NSString*)aFilename
{
    // Creates a mutable data object for updating with binary data, like a byte array
    NSMutableData *pdfData = [self createPDFDatafromUIView:aView];
    // Retrieves the document directories from the iOS device
    NSArray* documentDirectories = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask,YES);
    NSString* documentDirectory = [documentDirectories objectAtIndex:0];
    documentDirectoryFilename = [documentDirectory stringByAppendingPathComponent:aFilename];
    // instructs the mutable data object to write its context to a file on disk
    [pdfData writeToFile:documentDirectoryFilename atomically:YES];
    NSLog(@"documentDirectoryFileName: %@",documentDirectoryFilename);
    return documentDirectoryFilename;
}
-(NSMutableData *)createPDFDatafromUIView:(UIView*)aView
{
    // Creates a mutable data object for updating with binary data, like a byte array
    NSMutableData *pdfData = [NSMutableData data];
    // Points the pdf converter to the mutable data object and to the UIView to be converted
    UIGraphicsBeginPDFContextToData(pdfData, aView.bounds, nil);
    UIGraphicsBeginPDFPage();
    CGContextRef pdfContext = UIGraphicsGetCurrentContext();
    // draws rect to the view and thus this is captured by UIGraphicsBeginPDFContextToData
    [aView.layer renderInContext:pdfContext];
    // remove PDF rendering context
    UIGraphicsEndPDFContext();
    return pdfData;
}
- (UIViewController *)printInteractionControllerParentViewController:   (UIPrintInteractionController *)printInteractionController
{
    return self.navigationController;
}
- (void)printInteractionControllerDidPresentPrinterOptions:(UIPrintInteractionController *)printInteractionController
{
    // self.navigationController.topViewController.navigationController.navigationBar.tintColor=[UIColor redColor];
    self.navigationController.navigationBar.tintColor = AppThemeColor;
    
    // self.navigationController.topViewController.navigationController.navigationBar.barTintColor=[UIColor purpleColor];
    self.navigationController.topViewController.navigationController.navigationBar.tintColor=headercolor;
}
-(void) backBtnClicked
{
    [delegate.myorderParticularArray replaceObjectAtIndex:0 withObject:[orderDetailArray objectAtIndex:0]];
    [self.navigationController popViewControllerAnimated:YES];
}

#pragma mark - popup
-(void) MoreBtnPopup:(id)sender{
    int section = (int)[sender tag]/100;
    int index =((int)[sender tag] - (section*100))-1;
    
    NSLog(@"section:%d",section);
    NSLog(@"index:%d",index);
    

    
    MoreViewPopup = [[[UIView alloc] init] autorelease];
    [MoreViewPopup setFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight)];
    [MoreViewPopup setBackgroundColor:[UIColor colorWithRed:0/255.0f green:0/255.0f blue:0/255.0f alpha:0.2f]];
    
    self.popup = [KOPopupView popupView];
    [self.popup.handleView addSubview:MoreViewPopup];
    MoreViewPopup.center = CGPointMake(self.popup.handleView.frame.size.width/2.0,
                                       self.popup.handleView.frame.size.height/2.0);
    
    UIButton * closepopupBtn = [[[UIButton alloc] init] autorelease];
    [closepopupBtn setFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight)];
    [closepopupBtn addTarget:self action:@selector(closePopup) forControlEvents:UIControlEventTouchUpInside];
    [MoreViewPopup addSubview:closepopupBtn];
    
    UIButton * shippingdetBtn = [[[UIButton alloc] init] autorelease];
    [shippingdetBtn setFrame:CGRectMake(10, delegate.windowHeight-280, delegate.windowWidth-20, 60)];
    [shippingdetBtn setTitleColor:headercolor forState:UIControlStateNormal];
    [shippingdetBtn setBackgroundColor:opwhitecolor];
    [shippingdetBtn setTitle:[delegate.languageDict objectForKey:@"shippingdetails"] forState:UIControlStateNormal];
    [shippingdetBtn setTag:(int)[sender tag]];
    [shippingdetBtn addTarget:self action:@selector(shippingBtnTapped) forControlEvents:UIControlEventTouchUpInside];
    [shippingdetBtn.titleLabel setFont:[UIFont fontWithName:appFontRegular size:20]];
    [shippingdetBtn.layer setCornerRadius:2];
    [shippingdetBtn.layer setMasksToBounds:YES];
    [MoreViewPopup addSubview:shippingdetBtn];
    
    UIButton * markReceiveBtn = [[[UIButton alloc] init] autorelease];
    [markReceiveBtn setFrame:CGRectMake(10, delegate.windowHeight-215, delegate.windowWidth-20, 60)];
    [markReceiveBtn setTag:(int)[sender tag]];
    [markReceiveBtn addTarget:self action:@selector(markasReceivedBtnTapped) forControlEvents:UIControlEventTouchUpInside];
    [markReceiveBtn setTitleColor:headercolor forState:UIControlStateNormal];
    [markReceiveBtn setBackgroundColor:opwhitecolor];
    [markReceiveBtn setTitle:[delegate.languageDict objectForKey:@"markasreceived"] forState:UIControlStateNormal];
    [markReceiveBtn.titleLabel setFont:[UIFont fontWithName:appFontRegular size:20]];
    [markReceiveBtn.layer setCornerRadius:2];
    [markReceiveBtn.layer setMasksToBounds:YES];
    [MoreViewPopup addSubview:markReceiveBtn];
    
    UIButton * cancelorderBtn = [[[UIButton alloc] init] autorelease];
    [cancelorderBtn setFrame:CGRectMake(10, delegate.windowHeight-150, delegate.windowWidth-20, 60)];
    [cancelorderBtn setTag:(int)[sender tag]];
    [cancelorderBtn addTarget:self action:@selector(cancelOrderBtnTapped) forControlEvents:UIControlEventTouchUpInside];
    [cancelorderBtn setTitleColor:headercolor forState:UIControlStateNormal];
    [cancelorderBtn setBackgroundColor:opwhitecolor];
    [cancelorderBtn setTitle:[delegate.languageDict objectForKey:@"cancelorder"] forState:UIControlStateNormal];
    [cancelorderBtn.titleLabel setFont:[UIFont fontWithName:appFontRegular size:20]];
    [cancelorderBtn.layer setCornerRadius:2];
    [cancelorderBtn.layer setMasksToBounds:YES];
    [MoreViewPopup addSubview:cancelorderBtn];
    
    UIButton * cancelBtn = [[[UIButton alloc] init] autorelease];
    [cancelBtn setFrame:CGRectMake(10, delegate.windowHeight-80, delegate.windowWidth-20, 60)];
    [cancelBtn addTarget:self action:@selector(closePopup) forControlEvents:UIControlEventTouchUpInside];
    [cancelBtn setBackgroundColor:AppThemeColor];
    [cancelBtn setTitle:[delegate.languageDict objectForKey:@"cancel"] forState:UIControlStateNormal];
    [cancelBtn.titleLabel setFont:[UIFont fontWithName:appFontRegular size:20]];
    [cancelBtn.layer setCornerRadius:2];
    [cancelBtn.layer setMasksToBounds:YES];
    [MoreViewPopup addSubview:cancelBtn];
    [self.popup show];
    
//    //add
//
//    UIButton * claimedBtn = [[[UIButton alloc] init] autorelease];
//    [claimedBtn setFrame:CGRectMake(10, markReceiveBtn.frame.origin.y+5, delegate.windowWidth-20, 60)];
//    [claimedBtn setTag:(int)[sender tag]];
//    [claimedBtn addTarget:self action:@selector(markasclaimBtnTapped) forControlEvents:UIControlEventTouchUpInside];
//    [claimedBtn setTitleColor:headercolor forState:UIControlStateNormal];
//    [claimedBtn setBackgroundColor:opwhitecolor];
//    [claimedBtn setTitle:[delegate.languageDict objectForKey:@"Claimed"] forState:UIControlStateNormal];
//    [claimedBtn.titleLabel setFont:[UIFont fontWithName:appFontRegular size:20]];
//    [claimedBtn.layer setCornerRadius:2];
//    [claimedBtn.layer setMasksToBounds:YES];
//    [MoreViewPopup addSubview:claimedBtn];

    
    if([[[orderDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"cancelled"]){
        [shippingdetBtn setFrame:CGRectMake(10, delegate.windowHeight-215, delegate.windowWidth-20, 0)];
        [markReceiveBtn setFrame:CGRectMake(10, delegate.windowHeight-150, delegate.windowWidth-20, 0)];
        [cancelorderBtn setFrame:CGRectMake(10, delegate.windowHeight-150, delegate.windowWidth-20, 0)];

    }else if([[[orderDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"pending"] || [[[orderDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"processing"]){
        [shippingdetBtn setFrame:CGRectMake(10, delegate.windowHeight-215, delegate.windowWidth-20, 0)];
        [markReceiveBtn setFrame:CGRectMake(10, delegate.windowHeight-150, delegate.windowWidth-20, 0)];
        if([[[orderDetailArray objectAtIndex:0] objectForKey:@"cancel"] isEqualToString:@"true"]){
            [cancelorderBtn setFrame:CGRectMake(10, delegate.windowHeight-150, delegate.windowWidth-20, 60)];
        }else{
            [cancelorderBtn setFrame:CGRectMake(10, delegate.windowHeight-150, delegate.windowWidth-20, 0)];
        }
    }else if([[[orderDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"paid"] || [[[orderDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"delivered"]){
        [shippingdetBtn setFrame:CGRectMake(10, delegate.windowHeight-150, delegate.windowWidth-20, 60)];
        [markReceiveBtn setFrame:CGRectMake(10, delegate.windowHeight-150, delegate.windowWidth-20, 0)];
        [cancelorderBtn setFrame:CGRectMake(10, delegate.windowHeight-150, delegate.windowWidth-20, 0)];
    }else if([[[orderDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"claimed"]){
        [shippingdetBtn setFrame:CGRectMake(10, delegate.windowHeight-215, delegate.windowWidth-20, 60)];
        [markReceiveBtn setFrame:CGRectMake(10, delegate.windowHeight-150, delegate.windowWidth-20, 60)];
        [cancelorderBtn setFrame:CGRectMake(10, delegate.windowHeight-150, delegate.windowWidth-20, 0)];
    }
    else if([[[orderDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"shipped"]){
        
        [shippingdetBtn setFrame:CGRectMake(10, delegate.windowHeight-215, delegate.windowWidth-20, 60)];
        [markReceiveBtn setFrame:CGRectMake(10, delegate.windowHeight-150, delegate.windowWidth-20, 60)];
        [cancelorderBtn setFrame:CGRectMake(10, delegate.windowHeight-150, delegate.windowWidth-20, 0)];
    }

}

-(void) MoreBtnPopupNew:(id)sender{
    int section = (int)[sender tag]/100;
    int index =((int)[sender tag] - (section*100))-1;
    
    NSLog(@"section:%d",section);
    NSLog(@"index:%d",index);
    

    UIAlertController *actionSheet = [UIAlertController alertControllerWithTitle:nil message:nil preferredStyle:UIAlertControllerStyleActionSheet];
    
    [actionSheet addAction:[UIAlertAction actionWithTitle:[delegate.languageDict objectForKey:@"cancel"] style:UIAlertActionStyleCancel handler:^(UIAlertAction *action) {
        // Cancel button tappped.
//        statusBar.backgroundColor = AppThemeColor;

        [self dismissViewControllerAnimated:YES completion:^{
        }];
    }]];
    
    
    
    if([[[orderDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"cancelled"]){
        
    }else if([[[orderDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"pending"] || [[[orderDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"processing"]){
       
        if([[[orderDetailArray objectAtIndex:0] objectForKey:@"cancel"] isEqualToString:@"true"]){
            [actionSheet addAction:[UIAlertAction actionWithTitle:[delegate.languageDict objectForKey:@"cancelorder"] style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
                [self cancelOrderBtnTapped];
                [self.view endEditing:YES];
            }]];
            
        }
    }else if([[[orderDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"paid"] || [[[orderDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"delivered"]){
        [actionSheet addAction:[UIAlertAction actionWithTitle:[delegate.languageDict objectForKey:@"shippingdetails"] style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
            [self shippingBtnTapped];
            [self.view endEditing:YES];
        }]];
       
    }else if([[[orderDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"claimed"]){
        [actionSheet addAction:[UIAlertAction actionWithTitle:[delegate.languageDict objectForKey:@"shippingdetails"] style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
            [self shippingBtnTapped];
            [self.view endEditing:YES];
        }]];

        [actionSheet addAction:[UIAlertAction actionWithTitle:[delegate.languageDict objectForKey:@"markasreceived"] style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
            [self markasReceivedBtnTapped];
            [self.view endEditing:YES];
        }]];
        


    }
    else if([[[orderDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"shipped"]){
        [actionSheet addAction:[UIAlertAction actionWithTitle:[delegate.languageDict objectForKey:@"shippingdetails"] style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
            [self shippingBtnTapped];
            [self.view endEditing:YES];
        }]];
        
        [actionSheet addAction:[UIAlertAction actionWithTitle:[delegate.languageDict objectForKey:@"markasreceived"] style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
            [self markasReceivedBtnTapped];
            [self.view endEditing:YES];
        }]];
        //add
        
        [actionSheet addAction:[UIAlertAction actionWithTitle:[delegate.languageDict objectForKey:@"claim"] style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
            [self markasclaimBtnTapped];
            [self.view endEditing:YES];
        }]];

    }
    [self presentViewController:actionSheet animated:YES completion:nil];

}


-(void)closePopup
{
    [self.popup hideAnimated:TRUE];
}

-(void) ShowMorePopup{
    [self.popup show];
}

#pragma mark - Popup action
-(void) shippingBtnTapped
{
    [self closePopup];
    shippingDetail * pageObj = [[shippingDetail alloc]initWithNibName:@"shippingDetail" bundle:nil];
    [pageObj loadtrackValues:[[orderDetailArray objectAtIndex:0] objectForKey:@"orderid"] type:@"myorder"];
    [self.navigationController pushViewController:pageObj animated:YES];
    [pageObj release];
}

-(void) markasReceivedBtnTapped
{
    [self closePopup];

    status = @"Delivered";
    [self orderstatus:apiusername api_password:apipassword orderid:[[orderDetailArray objectAtIndex:0] objectForKey:@"orderid"] chstatus:@"Delivered" subject:@"" message:@"" id:@"" shippingdate:@"" couriername:@"" courierservice:@"" trackid:@"" notes:@""];
}

-(void) cancelOrderBtnTapped
{
    [self closePopup];
    
    UIAlertController * alert = [UIAlertController
                                 alertControllerWithTitle:nil
                                 message:[delegate.languageDict objectForKey:@"Are you sure, you want to cancel the order?"]
                                 preferredStyle:UIAlertControllerStyleAlert];
    UIAlertAction* yesButton = [UIAlertAction
                                actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                style:UIAlertActionStyleDefault
                                handler:^(UIAlertAction * action) {
                                    status = @"cancel";
                                    [self orderstatus:apiusername api_password:apipassword orderid:[[orderDetailArray objectAtIndex:0] objectForKey:@"orderid"] chstatus:@"cancel" subject:@"" message:@"" id:@"" shippingdate:@"" couriername:@"" courierservice:@"" trackid:@"" notes:@""];
                                }];
    [alert addAction:yesButton];
    UIAlertAction* cancelButton = [UIAlertAction
                                actionWithTitle:[delegate.languageDict objectForKey:@"cancel"]
                                style:UIAlertActionStyleCancel
                                handler:^(UIAlertAction * action) {
                                    
                                }];
    [alert addAction:cancelButton];
    [self presentViewController:alert animated:YES completion:nil];
    

}
//add
-(void) markasclaimBtnTapped
{
    [self closePopup];

    
    UIAlertController * alert = [UIAlertController
                                 alertControllerWithTitle:nil
                                 message:@"Are you sure, you want to claim the order?"
                                 preferredStyle:UIAlertControllerStyleAlert];
    
    
    
    UIAlertAction* yesButton = [UIAlertAction
                                actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                style:UIAlertActionStyleDefault
                                handler:^(UIAlertAction * action) {
                                    status = @"claim";
                                    
                                    [self orderstatus:apiusername api_password:apipassword orderid:[[orderDetailArray objectAtIndex:0] objectForKey:@"orderid"] chstatus:@"claim" subject:@"" message:@"" id:@"" shippingdate:@"" couriername:@"" courierservice:@"" trackid:@"" notes:@""];
                                }];
    
    UIAlertAction* noButton = [UIAlertAction
                               actionWithTitle:[delegate.languageDict objectForKey:@"cancel"]
                               style:UIAlertActionStyleDefault
                               handler:^(UIAlertAction * action) {
                                   //Handle no, thanks button
                               }];
    
    [alert addAction:yesButton];
    [alert addAction:noButton];
    [self presentViewController:alert animated:YES completion:nil];


    
}

#pragma mark - Loading Progresswheel Initialize

-(void) loadingIndicator
{
    _multiColorLoader=[[BLMultiColorLoader alloc]init];
    _multiColorLoader.lineWidth = 4.0;
    _multiColorLoader.colorArray = [NSArray arrayWithObjects:AppThemeColor, nil];
    [_multiColorLoader setFrame:CGRectMake((delegate.windowWidth/2)-15, (delegate.windowHeight-150)/2, 30, 30)];
    [_multiColorLoader startAnimation];
    [self.view addSubview:_multiColorLoader];
    [_multiColorLoader setHidden:YES];
    [_multiColorLoader stopAnimation];
}
-(void) startLoadig
{
    [_multiColorLoader setHidden:NO];
    [_multiColorLoader startAnimation];
    [self.view setUserInteractionEnabled:NO];
}
-(void) stopLoading
{
    [_multiColorLoader setHidden:YES];
    [_multiColorLoader stopAnimation];
    [self.view setUserInteractionEnabled:YES];
}

#pragma mark - TableViewDataSource
-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    return 1;
}


-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    if(indexPath.row==0){
        return 300;
    }else if(indexPath.row==1){
        
        if ([[[[orderDetailArray objectAtIndex:0] objectForKey:@"address"] objectForKey:@"nickname"]  isEqual: @"Json Error"]){
            
            CGSize titleLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:[delegate.languageDict objectForKey:@"shippingaddress"] font:[UIFont fontWithName:appFontBold size:delegate.titleSize] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
            
            CGSize nicknameLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:[[[delegate.buynowArray objectAtIndex:0] objectForKey:@"shippingaddress"] objectForKey:@"pickup_point_operator"] font:[UIFont fontWithName:appFontBold size:delegate.titleSize] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
            
            CGSize fullnameLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:[[[delegate.buynowArray objectAtIndex:0] objectForKey:@"shippingaddress"] objectForKey:@"pickup_point_operator"] font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
            CGSize address1LblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:[[[delegate.buynowArray objectAtIndex:0] objectForKey:@"shippingaddress"] objectForKey:@"pickup_point"] font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
            
            CGSize cityLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:[[[delegate.buynowArray objectAtIndex:0] objectForKey:@"shippingaddress"] objectForKey:@"pickup_point_operator"] font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
            CGSize phonenoLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:[[[delegate.buynowArray objectAtIndex:0] objectForKey:@"shippingaddress"] objectForKey:@"pickup_point_operator"] font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
            
           
            
            CGFloat height =  nicknameLblSuggestedSize.height
            + titleLblSuggestedSize.height
            + fullnameLblSuggestedSize.height
            + address1LblSuggestedSize.height
            + cityLblSuggestedSize.height
            + phonenoLblSuggestedSize.height ;
            
            return height+280;
        }else{
        
            CGSize titleLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:[delegate.languageDict objectForKey:@"address"] font:[UIFont fontWithName:appFontBold size:delegate.titleSize] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
        
        
        CGSize nicknameLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:[[[orderDetailArray objectAtIndex:0] objectForKey:@"shippingaddress"] objectForKey:@"nickname"] font:[UIFont fontWithName:appFontBold size:delegate.titleSize] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
        CGSize fullnameLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:[[[orderDetailArray objectAtIndex:0] objectForKey:@"shippingaddress"] objectForKey:@"name"] font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
        CGSize address1LblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:[[[orderDetailArray objectAtIndex:0] objectForKey:@"shippingaddress"] objectForKey:@"address1"] font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
            
//        CGSize address2LblSuggestedSize;
//        if([[[[orderDetailArray objectAtIndex:0] objectForKey:@"shippingaddress"] objectForKey:@"address2"] length]!=0){
//            address2LblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize: [[[orderDetailArray objectAtIndex:0] objectForKey:@"shippingaddress"] objectForKey:@"address2"] font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
//        }else{
//            address2LblSuggestedSize = CGSizeMake(0, 0);
//        }
            
        CGSize cityLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:[[[orderDetailArray objectAtIndex:0] objectForKey:@"shippingaddress"] objectForKey:@"city"] font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
       // CGSize stateLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:[[[orderDetailArray objectAtIndex:0] objectForKey:@"shippingaddress"] objectForKey:@"state"] font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
        CGSize countryLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:[[[orderDetailArray objectAtIndex:0] objectForKey:@"shippingaddress"] objectForKey:@"country"] font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
        CGSize phonenoLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:[[[orderDetailArray objectAtIndex:0] objectForKey:@"shippingaddress"] objectForKey:@"phone"] font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
        
        
        CGFloat height =  nicknameLblSuggestedSize.height
        + titleLblSuggestedSize.height
        + fullnameLblSuggestedSize.height
        + address1LblSuggestedSize.height
        + cityLblSuggestedSize.height
        + countryLblSuggestedSize.height
        + phonenoLblSuggestedSize.height;
        
        NSLog(@"print addres %@",[orderDetailArray objectAtIndex:0]);
//        if([[[[orderDetailArray objectAtIndex:0] objectForKey:@"shippingaddress"] objectForKey:@"address2"] length]!=0){
//            return height+210;
//        }else{
//            return height+210;
//        }
            return height+180;
        }
    }else if(indexPath.row==([self tableView:tableView numberOfRowsInSection:0]-1))
    {
        return 230;
    }
    else
    {
        NSString * describtionStr = [[orderDetailArray objectAtIndex:0] objectForKey:@"review_des"];
        
        CGSize size = [delegate.sizeMakeClass lableSuggetionSize:describtionStr font:[UIFont fontWithName:appFontRegular size:15] lableWidth:delegate.windowWidth-40 lableHeight:MAXFLOAT];

        
        float height = 112+size.height;
        return height;
    }
    return 5;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    if([[[orderDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"delivered"])
    {
        if ([[[orderDetailArray objectAtIndex:0] objectForKey:@"rating"]floatValue]!=0)
        {
            return 4;
        }
        else
        {
        return 3;
        }

    }
    return 3;

}
- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    static NSString *cellIdentifier = @"cellIdentifier";
    
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellIdentifier];
    
    if (cell == nil)
    {
        cell = [[[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault
                                       reuseIdentifier:cellIdentifier] autorelease];
    }
    [cell setSelectionStyle:UITableViewCellSelectionStyleNone];
    [[cell.contentView subviews] makeObjectsPerformSelector:@selector(removeFromSuperview)];
    
    UIView * contentView = [[[UIView alloc] init] autorelease];
    [contentView setBackgroundColor:whitecolor];
    [contentView setFrame:CGRectMake(0, 0, delegate.windowWidth, 450)];
    
    if(indexPath.row==0){
        [contentView setFrame:CGRectMake(0, 0, delegate.windowWidth, 300)];

        UIImageView * Itemimage = [[[UIImageView alloc]init]autorelease];
        [Itemimage setContentMode:UIViewContentModeScaleAspectFill];
        Itemimage.layer.masksToBounds=YES;
        [Itemimage setFrame:CGRectMake(0, 0, delegate.windowWidth, 200)];
        [Itemimage sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",[[[orderDetailArray objectAtIndex:0] objectForKey:@"orderitems"] objectForKey:@"orderImage"]]] placeholderImage:[UIImage imageNamed:@"defaultuser"]];
        [contentView addSubview:Itemimage];
        
        UIView * transBgView = [UIView new];
        [transBgView setFrame:CGRectMake(0, 0, delegate.windowWidth, 200)];
        [transBgView setBackgroundColor:[UIColor colorWithRed:0 green:0 blue:0 alpha:0.5]];
        
        UILabel * reviewHeaderLabel = [[[UILabel alloc] init] autorelease];
        [reviewHeaderLabel setText:[delegate.languageDict objectForKey:@"Review and rating based on the experience"]];
        [reviewHeaderLabel setFont:[UIFont fontWithName:appFontRegular size:15]];
        [reviewHeaderLabel setTextColor:headercolor];
        [reviewHeaderLabel setFrame:CGRectMake(20, 50, delegate.windowWidth-40, 25)];
        reviewHeaderLabel.textColor = whitecolor;
        [reviewHeaderLabel setTextAlignment:NSTextAlignmentCenter];
        

        TPFloatRatingView * ratingView = [[TPFloatRatingView alloc]init];
        ratingView.emptySelectedImage = [[UIImage imageNamed:@"StarEmpty"] ez_tintedImageWithColor:whitecolor];
        ratingView.fullSelectedImage = [[UIImage imageNamed:@"StarFull"] ez_tintedImageWithColor:Starcolor];
        ratingView.contentMode = UIViewContentModeScaleAspectFill;
        ratingView.maxRating = 5;
        ratingView.minRating = 0;
        ratingView.rating = 0.0;
        ratingView.editable = NO;
        ratingView.halfRatings = YES;
        ratingView.floatRatings = NO;
        [ratingView setFrame:CGRectMake((delegate.windowWidth-110)/2,80,110,20)];

        UIButton * writereivew = [UIButton buttonWithType:UIButtonTypeCustom];
        [writereivew setBackgroundColor:clearcolor];
        [writereivew setBackgroundColor:AppThemeColor];
        [writereivew.layer setCornerRadius:5];
        [writereivew setTitle:[delegate.languageDict objectForKey:@"Write a review"] forState:UIControlStateNormal];
        [writereivew setTitle:[delegate.languageDict objectForKey:@"Write a review"] forState:UIControlStateSelected];
        [writereivew.titleLabel setFont:[UIFont fontWithName:appFontRegular size:15]];
        [writereivew setTitleColor:whitecolor forState:UIControlStateNormal];
        [writereivew setTitleColor:whitecolor forState:UIControlStateSelected];
        [writereivew setFrame:CGRectMake((delegate.windowWidth-120)/2,115,120,30)];
        [writereivew addTarget:self action:@selector(writereviewTapped:) forControlEvents:UIControlEventTouchUpInside];
        
         if([[[orderDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"paid"] || [[[orderDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"delivered"]){
        if ([[[orderDetailArray objectAtIndex:0] objectForKey:@"rating"]floatValue]==0)
        {
            [contentView addSubview:transBgView];
            [contentView addSubview:writereivew];
            [contentView addSubview:ratingView];
            [contentView addSubview:reviewHeaderLabel];

        }
         }
        
        
        UILabel * itemLabel = [[[UILabel alloc] init] autorelease];
        [itemLabel setText:[delegate attributestringtostring:[[[orderDetailArray objectAtIndex:0] objectForKey:@"orderitems"] objectForKey:@"itemname"]]];
        [itemLabel setFont:[UIFont fontWithName:appFontRegular size:20]];
        [itemLabel setTextColor:headercolor];
        [itemLabel setFrame:CGRectMake(20, 205, delegate.windowWidth-40, 35)];
        [contentView addSubview:itemLabel];
        
        UILabel * pricelabel = [[[UILabel alloc] init] autorelease];
        [pricelabel setText:[NSString stringWithFormat:@"%@ %.2f",[[[orderDetailArray objectAtIndex:0] objectForKey:@"orderitems"] objectForKey:@"cSymbol"],[[[[orderDetailArray objectAtIndex:0] objectForKey:@"orderitems"] objectForKey:@"price"] doubleValue]]];
        [pricelabel setFont:[UIFont fontWithName:appFontBold size:22]];
        [pricelabel setTextColor:headercolor];
        [pricelabel setFrame:CGRectMake(20, 235, delegate.windowWidth-40, 30)];
        [contentView addSubview:pricelabel];
        
        
        UILabel * statusLabel = [[[UILabel alloc] init] autorelease];
        [statusLabel setFont:[UIFont fontWithName:appFontRegular size:14]];
        [statusLabel setTextColor:whitecolor];
        [statusLabel setTextAlignment:NSTextAlignmentCenter];
        [contentView addSubview:statusLabel];
        NSString * statusstr = @"";
        if([[[orderDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"cancelled"]){
            statusstr = [delegate.languageDict objectForKey:@"Order Canceled"];
            [statusLabel setBackgroundColor:redcolor];
        }else if([[[orderDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"pending"]){
            statusstr = [delegate.languageDict objectForKey:@"Pending"];
            [statusLabel setBackgroundColor:headercolor];
        }else if( [[[orderDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"processing"]){
            statusstr = [delegate.languageDict objectForKey:@"Under Processing"];
            [statusLabel setBackgroundColor:headercolor];
        }else if([[[orderDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"paid"] || [[[orderDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"delivered"]){
            statusstr = [delegate.languageDict objectForKey:@"Item delivered"];
            [statusLabel setBackgroundColor:AppThemeColor];
        }else if([[[orderDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"claimed"]){
            statusstr = [delegate.languageDict objectForKey:@"Claimed"];
            [statusLabel setBackgroundColor:AppThemeColor];
        }else if([[[orderDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"shipped"]){
            statusstr = [delegate.languageDict objectForKey:@"Item shipped"];
            [statusLabel setBackgroundColor:soldOutColor];
        }
        [statusLabel setText:statusstr];
        statusLabel.layer.cornerRadius=3;
        statusLabel.layer.masksToBounds=YES;
        [statusLabel setFrame:CGRectMake(20, 265, statusLabel.intrinsicContentSize.width+20, 25)];
        if([delegate.languageSelected isEqualToString:@"Arabic"]){
            [itemLabel setTextAlignment:NSTextAlignmentRight];
            [pricelabel setTextAlignment:NSTextAlignmentRight];
            [statusLabel setFrame:CGRectMake(delegate.windowWidth-(statusLabel.intrinsicContentSize.width+40), 265, statusLabel.intrinsicContentSize.width+20, 25)];

        }
    }else if(indexPath.row==1){
        
        [contentView setFrame:CGRectMake(0, 0, delegate.windowWidth, 500)];
        UILabel * sellernameLbl = [[[UILabel alloc] init] autorelease];
        [sellernameLbl setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"sellername"]]];
        [sellernameLbl setFont:[UIFont fontWithName:appFontRegular size:12]];
        [sellernameLbl setTextColor:filterHeadercolor];
        [sellernameLbl setFrame:CGRectMake(20, 5, 125, 20)];
        [contentView addSubview:sellernameLbl];
        
        UILabel * sellerLabel = [[[UILabel alloc] init] autorelease];
        [sellerLabel setText:[[[orderDetailArray objectAtIndex:0] objectForKey:@"orderitems"] objectForKey:@"seller_name"]];
        [sellerLabel setFont:[UIFont fontWithName:appFontRegular size:16]];
        [sellerLabel setTextColor:headercolor];
        [sellerLabel setFrame:CGRectMake(20, 25, 125, 20)];
        [contentView addSubview:sellerLabel];
        
        UIView *lineview = [[[UIView alloc] init] autorelease];
        [lineview setBackgroundColor:BackGroundColor];
        [lineview setFrame:CGRectMake(150, 5, 0.5, 40)];
        [contentView addSubview:lineview];
        
        UILabel * paymentLabel = [[[UILabel alloc] init] autorelease];
        [paymentLabel setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"paymenttype"]]];
        [paymentLabel setFont:[UIFont fontWithName:appFontRegular size:12]];
        [paymentLabel setTextColor:filterHeadercolor];
        [paymentLabel setFrame:CGRectMake(175, 5, 150, 20)];
        [contentView addSubview:paymentLabel];
        
        UILabel * paymentlbl = [[[UILabel alloc] init] autorelease];
        [paymentlbl setText:[[orderDetailArray objectAtIndex:0] objectForKey:@"payment_type"]];
        [paymentlbl setFont:[UIFont fontWithName:appFontRegular size:16]];
        [paymentlbl setTextColor:headercolor];
        [paymentlbl setFrame:CGRectMake(175, 25, 150, 20)];
        [contentView addSubview:paymentlbl];
        
        UIView *lineviewTwo = [[[UIView alloc] init] autorelease];
        [lineviewTwo setBackgroundColor:BackGroundColor];
        [lineviewTwo setFrame:CGRectMake(20, 55, delegate.windowWidth-40, 0.5)];
        [contentView addSubview:lineviewTwo];
        
        UILabel * orderLbl = [[[UILabel alloc] init] autorelease];
        [orderLbl setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"ORDER ID"]]];
        [orderLbl setFont:[UIFont fontWithName:appFontRegular size:12]];
        [orderLbl setTextColor:filterHeadercolor];
        [orderLbl setFrame:CGRectMake(20, 65, 125, 20)];
        [contentView addSubview:orderLbl];
        
        UILabel * orderIDLbl = [[[UILabel alloc] init] autorelease];
        [orderIDLbl setText:[NSString stringWithFormat:@"%@",[[orderDetailArray objectAtIndex:0] objectForKey:@"orderid"]]];
        [orderIDLbl setFont:[UIFont fontWithName:appFontRegular size:16]];
        [orderIDLbl setTextColor:headercolor];
        [orderIDLbl setFrame:CGRectMake(20, 90, 150, 20)];
        [contentView addSubview:orderIDLbl];
        
        UIView *orderlineview = [[[UIView alloc] init] autorelease];
        [orderlineview setBackgroundColor:BackGroundColor];
        [orderlineview setFrame:CGRectMake(150, 65, 0.5, 40)];
        [contentView addSubview:orderlineview];

        UILabel * TransactionLbl = [[[UILabel alloc] init] autorelease];
        [TransactionLbl setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"Transaction_id"]]];
        [TransactionLbl setFont:[UIFont fontWithName:appFontRegular size:12]];
        
        [TransactionLbl setTextColor:filterHeadercolor];
        [TransactionLbl setFrame:CGRectMake(175, 63, 150, 20)];
        [contentView addSubview:TransactionLbl];
        
        UILabel * TransactionIDLbl = [[[UILabel alloc] init] autorelease];
        [TransactionIDLbl setText:[[orderDetailArray objectAtIndex:0] objectForKey:@"transaction_id"]];
        [TransactionIDLbl setFont:[UIFont fontWithName:appFontRegular size:14]];
        [TransactionIDLbl setTextColor:headercolor];
        [TransactionIDLbl setNumberOfLines:2];
        [TransactionIDLbl setFrame:CGRectMake(175, 78, delegate.windowWidth- 180, 40)];
        [contentView addSubview:TransactionIDLbl];
        
        UIView *lineviewThree = [[[UIView alloc] init] autorelease];
        [lineviewThree setBackgroundColor:BackGroundColor];
        [lineviewThree setFrame:CGRectMake(20, 120, delegate.windowWidth-40, 0.5)];
        [contentView addSubview:lineviewThree];

        if([delegate.languageSelected isEqualToString:@"Arabic"]){
            [sellernameLbl setTextAlignment:NSTextAlignmentRight];
            [sellerLabel setTextAlignment:NSTextAlignmentRight];
            [paymentLabel setTextAlignment:NSTextAlignmentRight];
            [paymentlbl setTextAlignment:NSTextAlignmentRight];
            [orderLbl setTextAlignment:NSTextAlignmentRight];
            [orderIDLbl setTextAlignment:NSTextAlignmentRight];
            [TransactionLbl setTextAlignment:NSTextAlignmentRight];
            [TransactionIDLbl setTextAlignment:NSTextAlignmentRight];

            [sellernameLbl setFrame:CGRectMake(delegate.windowWidth-170, 5, 150, 20)];
            [sellerLabel setFrame:CGRectMake(delegate.windowWidth-170, 25, 150, 20)];
            [lineview setFrame:CGRectMake(delegate.windowWidth-170, 5, 0.5, 40)];
            [paymentLabel setFrame:CGRectMake(20, 5, delegate.windowWidth-210, 20)];
            [paymentlbl setFrame:CGRectMake(20, 25, delegate.windowWidth-210, 20)];
            
            [orderLbl setFrame:CGRectMake(delegate.windowWidth-170, 65, 150, 20)];
            [orderIDLbl setFrame:CGRectMake(delegate.windowWidth-170, 90, 150, 20)];
            [orderlineview setFrame:CGRectMake(delegate.windowWidth-170, 65, 0.5, 40)];
            [TransactionLbl setFrame:CGRectMake(20, 65, delegate.windowWidth-210, 20)];
            [TransactionIDLbl setFrame:CGRectMake(20, 90, delegate.windowWidth-210, 20)];
        }
        
        //Order Date | shipping date | delivery date
        {
            CGFloat width = (delegate.windowWidth-40)/3;
            UILabel * orderdtLabel = [[[UILabel alloc] init] autorelease];
            [orderdtLabel setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"orderdate"]]];
            [orderdtLabel setFont:[UIFont fontWithName:appFontRegular size:12]];
            [orderdtLabel setTextColor:filterHeadercolor];
            [orderdtLabel setFrame:CGRectMake(20, 130, width, 20)];
            [contentView addSubview:orderdtLabel];
            double unixTimeStamp1 = [[[orderDetailArray objectAtIndex:0] objectForKey:@"saledate"] doubleValue];
            NSTimeInterval _interval=unixTimeStamp1;
            NSDate *date1 = [NSDate dateWithTimeIntervalSince1970:_interval];
            NSDateFormatter *_formatter=[[NSDateFormatter alloc]init];
            [_formatter setLocale:[NSLocale currentLocale]];
            [_formatter setDateFormat:@"MMM dd yyyy"];
            NSString *_date=[self changeMonth:[_formatter stringFromDate:date1]];
            
            UILabel * orderDateLabel = [[[UILabel alloc] init] autorelease];
            [orderDateLabel setText:[_date uppercaseString]];
            [orderDateLabel setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
            [orderDateLabel setTextColor:headercolor];
            [orderDateLabel setFrame:CGRectMake(20, 150, delegate.windowWidth-40, 20)];
            [contentView addSubview:orderDateLabel];
            
            UIView *orderlineview = [[[UIView alloc] init] autorelease];
            [orderlineview setBackgroundColor:lineviewColor];
            [orderlineview setFrame:CGRectMake(width, 160, 5, 2)];
            
            UILabel * shippeddtLabel = [[[UILabel alloc] init] autorelease];
            [shippeddtLabel setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"shippeddate"]]];
            [shippeddtLabel setFont:[UIFont fontWithName:appFontRegular size:12]];
            [shippeddtLabel setTextColor:filterHeadercolor];
            [shippeddtLabel setFrame:CGRectMake(width +25, 130, width, 20)];
            
            UILabel * shippedDateLabel = [[[UILabel alloc] init] autorelease];
            [shippedDateLabel setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
            [shippedDateLabel setTextColor:headercolor];
            [shippedDateLabel setFrame:CGRectMake(width +25, 150, delegate.windowWidth-40, 20)];
            //
            if([[[orderDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"paid"] || [[[orderDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"delivered"] || ([[[orderDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"shipped"]) || [[[orderDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"claimed"] ){
//                [contentView addSubview:orderlineview];
                [contentView addSubview:shippeddtLabel];
                [contentView addSubview:shippedDateLabel];
                
                double shippedunixTimeStamp1 = [[[[orderDetailArray objectAtIndex:0] objectForKey:@"trackingdetails"] objectForKey:@"shippingdate"] doubleValue];
                NSTimeInterval _intervalshipped=shippedunixTimeStamp1;
                NSDate *shippeddate1 = [NSDate dateWithTimeIntervalSince1970:_intervalshipped];
                NSDateFormatter *_formattershipped=[[NSDateFormatter alloc]init];
                [_formattershipped setLocale:[NSLocale currentLocale]];
                [_formattershipped setDateFormat:@"MMM dd yyyy"];
                NSString *_dateshipped=[self changeMonth:[_formattershipped stringFromDate:shippeddate1]];
                [shippedDateLabel setText:[_dateshipped uppercaseString]];


            }else if([[[orderDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"shipped"]){
                
            }
            
            UIView *shippedlineview = [[[UIView alloc] init] autorelease];
            [shippedlineview setBackgroundColor:lineviewColor];
            [shippedlineview setFrame:CGRectMake((width+5)*2, 160, 5, 2)];
            
            UILabel * deliverdtLabel = [[[UILabel alloc] init] autorelease];
            [deliverdtLabel setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"deliverydate"]]];
            [deliverdtLabel setFont:[UIFont fontWithName:appFontRegular size:12]];
            [deliverdtLabel setTextColor:filterHeadercolor];
            [deliverdtLabel setFrame:CGRectMake(width*2 +25, 130, width, 20)];
            
                        
            UILabel * deliverDateLabel = [[[UILabel alloc] init] autorelease];
                      [deliverDateLabel setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
            [deliverDateLabel setTextColor:headercolor];
            [deliverDateLabel setFrame:CGRectMake(width*2 +25, 150, delegate.windowWidth-40, 20)];
            
            // || [[[orderDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"claimed"]
            if([[[orderDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"paid"] || [[[orderDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"delivered"]){
                
                if([[NSString stringWithFormat:@"%@",[[orderDetailArray objectAtIndex:0] objectForKey:@"deliverydate"]] isEqualToString:@""] || [[NSString stringWithFormat:@"%@",[[orderDetailArray objectAtIndex:0] objectForKey:@"deliverydate"]] isEqualToString:@"0"]){
                    
                }else{
//                [contentView addSubview:shippedlineview];
                [contentView addSubview:deliverdtLabel];
                [contentView addSubview:deliverDateLabel];
                }
                double deliverunixTimeStamp1 = [[[orderDetailArray objectAtIndex:0] objectForKey:@"deliverydate"] doubleValue];
                NSTimeInterval _intervaldeliver=deliverunixTimeStamp1;
                NSDate *deliverdate1 = [NSDate dateWithTimeIntervalSince1970:_intervaldeliver];
                NSDateFormatter *_formatterdeliver=[[NSDateFormatter alloc]init];
                [_formatterdeliver setLocale:[NSLocale currentLocale]];
                [_formatterdeliver setDateFormat:@"MMM dd yyyy"];
                NSString *_datedeliver=[self changeMonth:[_formatterdeliver stringFromDate:deliverdate1]];
                [deliverDateLabel setText:[_datedeliver uppercaseString]];

            }else if([[[orderDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"shipped"]){
                
            }
            
            
            
            if([delegate.languageSelected isEqualToString:@"Arabic"]){
                [orderdtLabel setTextAlignment:NSTextAlignmentRight];
                [orderDateLabel setTextAlignment:NSTextAlignmentRight];
                [shippeddtLabel setTextAlignment:NSTextAlignmentRight];
                [shippedDateLabel setTextAlignment:NSTextAlignmentRight];
                [deliverdtLabel setTextAlignment:NSTextAlignmentRight];
                [deliverDateLabel setTextAlignment:NSTextAlignmentRight];
                
                [orderdtLabel setFrame:CGRectMake(delegate.windowWidth-(width+20), 130, width-5, 20)];
                [orderDateLabel setFrame:CGRectMake(delegate.windowWidth-(width+20), 150, width-5, 20)];
                [shippeddtLabel setFrame:CGRectMake(delegate.windowWidth-(width*2+10), 130, width-5, 20)];
                [shippedDateLabel setFrame:CGRectMake(delegate.windowWidth-(width*2+10), 150, width-5, 20)];
                [deliverdtLabel setFrame:CGRectMake(20, 130, width-5, 20)];
                [deliverDateLabel setFrame:CGRectMake(20, 150, width-5, 20)];
                [orderlineview setFrame:CGRectMake(delegate.windowWidth-(width+10), 160, 5, 2)];
                [shippedlineview setFrame:CGRectMake(delegate.windowWidth-(width*2+10), 160, 5, 2)];
            }
        }
        
        UIView *lineviewFour = [[[UIView alloc] init] autorelease];
        [lineviewFour setBackgroundColor:BackGroundColor];
        [lineviewFour setFrame:CGRectMake(20, 180, delegate.windowWidth-40, 0.5)];
        [contentView addSubview:lineviewFour];
        
        //For address
        {
            
            
            UILabel * deliveradrsLbl = [[[UILabel alloc] init] autorelease];
            [deliveradrsLbl setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"deliveryaddress"]]];
            [deliveradrsLbl setFont:[UIFont fontWithName:appFontRegular size:12]];
            [deliveradrsLbl setTextColor:filterHeadercolor];
            [deliveradrsLbl setFrame:CGRectMake(20, 190, delegate.windowWidth-40, 20)];
            [contentView addSubview:deliveradrsLbl];
            
            
            
            if ([[[[orderDetailArray objectAtIndex:0] objectForKey:@"shippingaddress"] objectForKey:@"nickname"]  isEqual: @"Json Error"]){
                
                
                UILabel * titleLbl = [[[UILabel alloc]init]autorelease];
                titleLbl.backgroundColor = clearcolor;
                [titleLbl setFont:[UIFont fontWithName:appFontBold size:delegate.normalText]];
                titleLbl.lineBreakMode = NSLineBreakByWordWrapping;
                titleLbl.numberOfLines = 0;
                [titleLbl setTextColor:AppTextColor];
                [contentView addSubview:titleLbl];
                
                UILabel * nicknameLbl = [[[UILabel alloc]init]autorelease];
                nicknameLbl.backgroundColor = clearcolor;
                [nicknameLbl setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
                nicknameLbl.lineBreakMode = NSLineBreakByWordWrapping;
                nicknameLbl.numberOfLines = 0;
                [nicknameLbl setTextColor:AppTextColor];
                [contentView addSubview:nicknameLbl];
                
                UILabel * fullnameLbl = [[[UILabel alloc]init]autorelease];
                fullnameLbl.backgroundColor = clearcolor;
                [fullnameLbl setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
                fullnameLbl.lineBreakMode = NSLineBreakByWordWrapping;
                fullnameLbl.numberOfLines = 0;
                [fullnameLbl setTextColor:filterHeadercolor];
                [contentView addSubview:fullnameLbl];
                
                UILabel * address1Lbl = [[[UILabel alloc]init]autorelease];
                address1Lbl.backgroundColor = clearcolor;
                [address1Lbl setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
                address1Lbl.lineBreakMode = NSLineBreakByWordWrapping;
                address1Lbl.numberOfLines = 0;
                [address1Lbl setTextColor:filterHeadercolor];
                [contentView addSubview:address1Lbl];
                
               
                
                UILabel * countryLbl = [[[UILabel alloc]init]autorelease];
                countryLbl.backgroundColor = clearcolor;
                [countryLbl setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
                countryLbl.lineBreakMode = NSLineBreakByWordWrapping;
                countryLbl.numberOfLines = 0;
                [countryLbl setTextColor:filterHeadercolor];
                [contentView addSubview:countryLbl];
                
                UILabel * phonenoLbl = [[[UILabel alloc]init]autorelease];
                phonenoLbl.backgroundColor = clearcolor;
                [phonenoLbl setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
                phonenoLbl.lineBreakMode = NSLineBreakByWordWrapping;
                phonenoLbl.numberOfLines = 0;
                [phonenoLbl setTextColor:filterHeadercolor];
                [contentView addSubview:phonenoLbl];
                
                [titleLbl setText:[delegate.languageDict objectForKey:@"pickup"]];
                
                [nicknameLbl setText:[[[orderDetailArray objectAtIndex:0] objectForKey:@"shippingaddress"] objectForKey:@"pickup_full_name"]];
                [fullnameLbl setText:[[[orderDetailArray objectAtIndex:0] objectForKey:@"shippingaddress"] objectForKey:@"pickup_point_operator"]];
                [address1Lbl setText:[[[orderDetailArray objectAtIndex:0] objectForKey:@"shippingaddress"] objectForKey:@"pickup_point"]];
               
                [countryLbl setText:[[[orderDetailArray objectAtIndex:0] objectForKey:@"shippingaddress"] objectForKey:@"pickup_country"]];
                [phonenoLbl setText:[[[orderDetailArray objectAtIndex:0] objectForKey:@"shippingaddress"] objectForKey:@"pickup_phone"]];
                
                
                
                CGSize titleLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:titleLbl.text font:[UIFont fontWithName:appFontBold size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
                                                
                CGSize nicknameLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:nicknameLbl.text font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
                                                
                CGSize fullnameLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:fullnameLbl.text font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
                CGSize address1LblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:address1Lbl.text font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
               
                
                
                CGSize countryLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:countryLbl.text font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
                CGSize phonenoLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:phonenoLbl.text font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
                
                
                [titleLbl setFrame:CGRectMake(20,210,delegate.windowWidth-40,titleLblSuggestedSize.height+5)];
                [nicknameLbl setFrame:CGRectMake(20,titleLbl.frame.origin.y+titleLbl.frame.size.height+2,delegate.windowWidth-40,nicknameLblSuggestedSize.height)];
                [fullnameLbl setFrame:CGRectMake(20,nicknameLbl.frame.origin.y+nicknameLbl.frame.size.height+2,delegate.windowWidth-40,fullnameLblSuggestedSize.height)];
                [address1Lbl setFrame:CGRectMake(20,fullnameLbl.frame.origin.y+fullnameLbl.frame.size.height+2,delegate.windowWidth-40,address1LblSuggestedSize.height)];
                [countryLbl setFrame:CGRectMake(20,address1Lbl.frame.origin.y+address1Lbl.frame.size.height+2,delegate.windowWidth-40,countryLblSuggestedSize.height)];
                [phonenoLbl setFrame:CGRectMake(20,countryLbl.frame.origin.y+countryLbl.frame.size.height+2,delegate.windowWidth-40,phonenoLblSuggestedSize.height)];
                
                if([delegate.languageSelected isEqualToString:@"Arabic"]){
                    [titleLbl setTextAlignment:NSTextAlignmentRight];
                    [nicknameLbl setTextAlignment:NSTextAlignmentRight];
                    [fullnameLbl setTextAlignment:NSTextAlignmentRight];
                    [address1Lbl setTextAlignment:NSTextAlignmentRight];
                    [countryLbl setTextAlignment:NSTextAlignmentRight];
                    [phonenoLbl setTextAlignment:NSTextAlignmentRight];
                }
                [contentView setFrame:CGRectMake(0, 0, delegate.windowWidth, phonenoLbl.frame.origin.y+phonenoLbl.frame.size.height+3)];
            
            
            }else{
            
            UILabel * titleLbl = [[[UILabel alloc]init]autorelease];
            titleLbl.backgroundColor = clearcolor;
            [titleLbl setFont:[UIFont fontWithName:appFontBold size:delegate.normalText]];
            titleLbl.lineBreakMode = NSLineBreakByWordWrapping;
            titleLbl.numberOfLines = 0;
            [titleLbl setTextColor:AppTextColor];
            [contentView addSubview:titleLbl];
                
            
            UILabel * nicknameLbl = [[[UILabel alloc]init]autorelease];
            nicknameLbl.backgroundColor = clearcolor;
            [nicknameLbl setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
            nicknameLbl.lineBreakMode = NSLineBreakByWordWrapping;
            nicknameLbl.numberOfLines = 0;
            [nicknameLbl setTextColor:AppTextColor];
            [contentView addSubview:nicknameLbl];
            
            UILabel * fullnameLbl = [[[UILabel alloc]init]autorelease];
            fullnameLbl.backgroundColor = clearcolor;
            [fullnameLbl setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
            fullnameLbl.lineBreakMode = NSLineBreakByWordWrapping;
            fullnameLbl.numberOfLines = 0;
            [fullnameLbl setTextColor:filterHeadercolor];
            [contentView addSubview:fullnameLbl];
            
            UILabel * address1Lbl = [[[UILabel alloc]init]autorelease];
            address1Lbl.backgroundColor = clearcolor;
            [address1Lbl setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
            address1Lbl.lineBreakMode = NSLineBreakByWordWrapping;
            address1Lbl.numberOfLines = 0;
            [address1Lbl setTextColor:filterHeadercolor];
            [contentView addSubview:address1Lbl];
            
            UILabel * address2Lbl = [[[UILabel alloc]init]autorelease];
            address2Lbl.backgroundColor = clearcolor;
            [address2Lbl setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
            address2Lbl.lineBreakMode = NSLineBreakByWordWrapping;
            address2Lbl.numberOfLines = 0;
            [address2Lbl setTextColor:filterHeadercolor];
            [contentView addSubview:address2Lbl];
            
            UILabel * cityLbl = [[[UILabel alloc]init]autorelease];
            cityLbl.backgroundColor = clearcolor;
            [cityLbl setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
            cityLbl.lineBreakMode = NSLineBreakByWordWrapping;
            cityLbl.numberOfLines = 0;
            [cityLbl setTextColor:filterHeadercolor];
            [contentView addSubview:cityLbl];
            
            UILabel * stateLbl = [[[UILabel alloc]init]autorelease];
            stateLbl.backgroundColor = clearcolor;
            [stateLbl setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
            stateLbl.lineBreakMode = NSLineBreakByWordWrapping;
            stateLbl.numberOfLines = 0;
            [stateLbl setTextColor:filterHeadercolor];
            [contentView addSubview:stateLbl];
            
            UILabel * countryLbl = [[[UILabel alloc]init]autorelease];
            countryLbl.backgroundColor = clearcolor;
            [countryLbl setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
            countryLbl.lineBreakMode = NSLineBreakByWordWrapping;
            countryLbl.numberOfLines = 0;
            [countryLbl setTextColor:filterHeadercolor];
            [contentView addSubview:countryLbl];
                
            UILabel * postalLbl = [[[UILabel alloc]init]autorelease];
            postalLbl.backgroundColor = clearcolor;
            [postalLbl setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
            postalLbl.lineBreakMode = NSLineBreakByWordWrapping;
            postalLbl.numberOfLines = 0;
            [postalLbl setTextColor:filterHeadercolor];
            [contentView addSubview:postalLbl];
            
            UILabel * phonenoLbl = [[[UILabel alloc]init]autorelease];
            phonenoLbl.backgroundColor = clearcolor;
            [phonenoLbl setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
            phonenoLbl.lineBreakMode = NSLineBreakByWordWrapping;
            phonenoLbl.numberOfLines = 0;
            [phonenoLbl setTextColor:filterHeadercolor];
            [contentView addSubview:phonenoLbl];
            
                [titleLbl setText:[delegate.languageDict objectForKey:@"address"]];
                
           // [nicknameLbl setText:[[[orderDetailArray objectAtIndex:0] objectForKey:@"shippingaddress"] objectForKey:@"nickname"]];
            [fullnameLbl setText:[[[orderDetailArray objectAtIndex:0] objectForKey:@"shippingaddress"] objectForKey:@"name"]];
            [address1Lbl setText:[[[orderDetailArray objectAtIndex:0] objectForKey:@"shippingaddress"] objectForKey:@"address1"]];
           // [address2Lbl setText:[[[orderDetailArray objectAtIndex:0] objectForKey:@"shippingaddress"] objectForKey:@"address2"]];
            [cityLbl setText:[[[orderDetailArray objectAtIndex:0] objectForKey:@"shippingaddress"] objectForKey:@"city"]];
           // [stateLbl setText:[[[orderDetailArray objectAtIndex:0] objectForKey:@"shippingaddress"] objectForKey:@"state"]];
            [countryLbl setText:[[[orderDetailArray objectAtIndex:0] objectForKey:@"shippingaddress"] objectForKey:@"country"]];
            [postalLbl setText:[[[orderDetailArray objectAtIndex:0] objectForKey:@"shippingaddress"] objectForKey:@"zipcode"]];
            [phonenoLbl setText:[[[orderDetailArray objectAtIndex:0] objectForKey:@"shippingaddress"] objectForKey:@"phone"]];
                
                
                CGSize titleLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:titleLbl.text font:[UIFont fontWithName:appFontBold size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
                
            CGSize nicknameLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:nicknameLbl.text font:[UIFont fontWithName:appFontBold size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
            CGSize fullnameLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:fullnameLbl.text font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
            CGSize address1LblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:address1Lbl.text font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
            CGSize address2LblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize: address2Lbl.text font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
            CGSize cityLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:cityLbl.text font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
           
            CGSize countryLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:countryLbl.text font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
            CGSize postalLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:countryLbl.text font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
            CGSize phonenoLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:phonenoLbl.text font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
            
                
                [titleLbl setFrame:CGRectMake(20,210,delegate.windowWidth-40,titleLblSuggestedSize.height+5)];
                
           
            [fullnameLbl setFrame:CGRectMake(20,titleLbl.frame.origin.y+titleLbl.frame.size.height+2,delegate.windowWidth-40,fullnameLblSuggestedSize.height)];
            [address1Lbl setFrame:CGRectMake(20,fullnameLbl.frame.origin.y+fullnameLbl.frame.size.height+2,delegate.windowWidth-40,address1LblSuggestedSize.height)];
            
            [cityLbl setFrame:CGRectMake(20,address1Lbl.frame.origin.y+address1Lbl.frame.size.height+2,delegate.windowWidth-40,cityLblSuggestedSize.height)];
            
            [countryLbl setFrame:CGRectMake(20,cityLbl.frame.origin.y+cityLbl.frame.size.height+2,delegate.windowWidth-40,countryLblSuggestedSize.height)];
            [postalLbl setFrame:CGRectMake(20,countryLbl.frame.origin.y+countryLbl.frame.size.height+2,delegate.windowWidth-40,postalLblSuggestedSize.height)];
            [phonenoLbl setFrame:CGRectMake(20,postalLbl.frame.origin.y+postalLbl.frame.size.height+2,delegate.windowWidth-40,phonenoLblSuggestedSize.height)];
            [contentView setFrame:CGRectMake(0, 0, delegate.windowWidth, phonenoLbl.frame.origin.y+phonenoLbl.frame.size.height+10)];
                
            if([delegate.languageSelected isEqualToString:@"Arabic"]){
                [titleLbl setTextAlignment:NSTextAlignmentRight];
                [deliveradrsLbl setTextAlignment:NSTextAlignmentRight];
                [nicknameLbl setTextAlignment:NSTextAlignmentRight];
                [fullnameLbl setTextAlignment:NSTextAlignmentRight];
                [address1Lbl setTextAlignment:NSTextAlignmentRight];
                [address2Lbl setTextAlignment:NSTextAlignmentRight];
                [cityLbl setTextAlignment:NSTextAlignmentRight];
                [stateLbl setTextAlignment:NSTextAlignmentRight];
                [countryLbl setTextAlignment:NSTextAlignmentRight];
                [phonenoLbl setTextAlignment:NSTextAlignmentRight];
            }
        }
        }
    }
    else if(indexPath.row==([self tableView:tableView numberOfRowsInSection:0]-1))
    {
        
        NSLog(@"%ld",(long)[self tableView:tableView numberOfRowsInSection:0]);
        
        [contentView setFrame:CGRectMake(0, 0, delegate.windowWidth, 230)];
        
        
        UILabel * pricedetlabel = [[[UILabel alloc] init] autorelease];
        
        UIView *lineview = [[[UIView alloc] init] autorelease];
        [lineview setBackgroundColor:BackGroundColor];
        [lineview setFrame:CGRectMake(20, 50, delegate.windowWidth-40, 2)];
        [contentView addSubview:lineview];
        
        
        [pricedetlabel setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"pricedetails"]]];
        [pricedetlabel setFont:[UIFont fontWithName:appFontRegular size:12]];
        [pricedetlabel setTextColor:filterHeadercolor];
        [pricedetlabel setFrame:CGRectMake(20, 50, delegate.windowWidth-40, 50)];
        [contentView addSubview:pricedetlabel];

        UILabel * pricelabel = [[[UILabel alloc] init] autorelease];
        [pricelabel setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"price"] ]];
        [pricelabel setFont:[UIFont fontWithName:appFontBold size:delegate.normalText]];
        [pricelabel setTextColor:headercolor];
        [pricelabel setFrame:CGRectMake(20, 80, delegate.windowWidth-40, 50)];
        [contentView addSubview:pricelabel];
        
        UILabel * priceamtlabel = [[[UILabel alloc] init] autorelease];
        [priceamtlabel setText:[NSString stringWithFormat:@"%@ %.2f",[[[orderDetailArray objectAtIndex:0] objectForKey:@"orderitems"] objectForKey:@"cSymbol"],[[[[orderDetailArray objectAtIndex:0] objectForKey:@"orderitems"] objectForKey:@"price"] doubleValue]]];
        [priceamtlabel setFont:[UIFont fontWithName:appFontBold size:delegate.normalText]];
        [priceamtlabel setTextAlignment:NSTextAlignmentRight];
        [priceamtlabel setTextColor:headercolor];
        [priceamtlabel setFrame:CGRectMake(20, 80, delegate.windowWidth-40, 50)];
        [contentView addSubview:priceamtlabel];

        
//        UIView *lineview = [[[UIView alloc] init] autorelease];
//        [lineview setBackgroundColor:BackGroundColor];
//        [lineview setFrame:CGRectMake(20, 80, delegate.windowWidth-40, 1)];
//        [contentView addSubview:lineview];
        
        UILabel * shippinglabel = [[[UILabel alloc] init] autorelease];
        [shippinglabel setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"shippingfee"]]];
        [shippinglabel setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
        [shippinglabel setTextColor:headercolor];
        [shippinglabel setFrame:CGRectMake(20, 110, delegate.windowWidth-40, 50)];
        [contentView addSubview:shippinglabel];
        
        UILabel * shippingamtlabel = [[[UILabel alloc] init] autorelease];
        [shippingamtlabel setText:[NSString stringWithFormat:@"%@ %.2f",[[[orderDetailArray objectAtIndex:0] objectForKey:@"orderitems"] objectForKey:@"cSymbol"],[[[[orderDetailArray objectAtIndex:0] objectForKey:@"orderitems"] objectForKey:@"shipping_cost"] doubleValue]]];
        [shippingamtlabel setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
        [shippingamtlabel setTextAlignment:NSTextAlignmentRight];
        [shippingamtlabel setTextColor:headercolor];
        [shippingamtlabel setFrame:CGRectMake(20,110, delegate.windowWidth-40, 50)];
        [contentView addSubview:shippingamtlabel];
        
//        UIView *lineviewone = [[[UIView alloc] init] autorelease];
//        [lineviewone setBackgroundColor:BackGroundColor];
//        [lineviewone setFrame:CGRectMake(20, 80, delegate.windowWidth-40, 1)];
//        [contentView addSubview:lineviewone];
        
        
        UILabel * buyercommlbl = [[[UILabel alloc] init] autorelease];
        [buyercommlbl setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"Commissionfee"]]];
        [buyercommlbl setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
        [buyercommlbl setTextColor:headercolor];
        [buyercommlbl setFrame:CGRectMake(20, 140, delegate.windowWidth-40, 50)];
        [contentView addSubview:buyercommlbl];
        
        UILabel * buyercommissin = [[[UILabel alloc] init] autorelease];
        [buyercommissin setText:[NSString stringWithFormat:@"%@ %.2f",[[[orderDetailArray objectAtIndex:0] objectForKey:@"orderitems"] objectForKey:@"cSymbol"],[[[[orderDetailArray objectAtIndex:0] objectForKey:@"orderitems"] objectForKey:@"buyer_commission_price"] doubleValue]]];
        [buyercommissin setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
        [buyercommissin setTextAlignment:NSTextAlignmentRight];
        [buyercommissin setTextColor:headercolor];
        [buyercommissin setFrame:CGRectMake(20, 140, delegate.windowWidth-40, 50)];
        [contentView addSubview:buyercommissin];
        
//        UIView *lineviewtwo = [[[UIView alloc] init] autorelease];
//        [lineviewtwo setBackgroundColor:BackGroundColor];
//        [lineviewtwo setFrame:CGRectMake(20, 130, delegate.windowWidth-40, 1)];
//        [contentView addSubview:lineviewtwo];
       
        UILabel * ordertotlabel = [[[UILabel alloc] init] autorelease];
        [ordertotlabel setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"ordertotal"]]];
        [ordertotlabel setFont:[UIFont fontWithName:appFontBold size:delegate.normalText]];
        [ordertotlabel setTextColor:headercolor];
        [ordertotlabel setFrame:CGRectMake(20, 180, delegate.windowWidth-40, 50)];
        [contentView addSubview:ordertotlabel];
        
        UILabel * ordertotamtlabel = [[[UILabel alloc] init] autorelease];
       // [ordertotamtlabel setText:[NSString stringWithFormat:@"%@ %.2f",[[[orderDetailArray objectAtIndex:0] objectForKey:@"orderitems"] objectForKey:@"cSymbol"],[[[orderDetailArray objectAtIndex:0] objectForKey:@"price"] doubleValue]]];
        
        [ordertotamtlabel setFont:[UIFont fontWithName:appFontBold size:delegate.normalText]];
        [ordertotamtlabel setTextAlignment:NSTextAlignmentRight];
        [ordertotamtlabel setTextColor:headercolor];
        [ordertotamtlabel setFrame:CGRectMake(20, 180, delegate.windowWidth-40, 50)];
        [contentView addSubview:ordertotamtlabel];
        
        
        NSNumber *a = [[[orderDetailArray objectAtIndex:0] objectForKey:@"orderitems"] objectForKey:@"shipping_cost"];
        NSString *a1 = [NSString stringWithFormat:@"%@",a];
        NSNumber *p = [[[orderDetailArray objectAtIndex:0] objectForKey:@"orderitems"] objectForKey:@"price"];
        NSString *p3 = [NSString stringWithFormat:@"%@",p];
        NSNumber *b = [[[orderDetailArray objectAtIndex:0] objectForKey:@"orderitems"] objectForKey:@"buyer_commission_price"];
        NSString *b1 = [NSString stringWithFormat:@"%@",b];
        
        
        NSString *p1 ;
        if (delegate.offerPayment)
        {
            p1 = delegate.offer_price;
        }
        else
        {
           p1= [NSString stringWithFormat:@"%@",p];
        }
        NSString *p2 = [p1 stringByReplacingOccurrencesOfString:@
                        "," withString:@""];
        
        double c = [a1 doubleValue] + [p2 doubleValue] + [b1 doubleValue];
        
        NSLog(@"%.02f",c);
        
        NSString * ordertotal = [NSString stringWithFormat:@"%.02f",c];
        
        [ordertotamtlabel setText:[NSString stringWithFormat:@"%@ %@",[[[orderDetailArray objectAtIndex:0] objectForKey:@"orderitems"] objectForKey:@"cSymbol"],ordertotal]];

        UIView *lineviewthree = [[[UIView alloc] init] autorelease];
        [lineviewthree setBackgroundColor:BackGroundColor];
        [lineviewthree setFrame:CGRectMake(20, 180, delegate.windowWidth-40, 1)];
        [contentView addSubview:lineviewthree];
        if([delegate.languageSelected isEqualToString:@"Arabic"]){
            [pricedetlabel setTextAlignment:NSTextAlignmentRight];
            [pricelabel setTextAlignment:NSTextAlignmentRight];
            [priceamtlabel setTextAlignment:NSTextAlignmentLeft];
            [shippinglabel setTextAlignment:NSTextAlignmentRight];
            [shippingamtlabel setTextAlignment:NSTextAlignmentLeft];
            [ordertotlabel setTextAlignment:NSTextAlignmentRight];
            [ordertotamtlabel setTextAlignment:NSTextAlignmentLeft];
        }
    }
    else
    {
        
        UILabel * reviewHeadeLabel = [UILabel new];
        [reviewHeadeLabel setFrame:CGRectMake(20,5,100,20)];
        [reviewHeadeLabel setFont:[UIFont fontWithName:appFontRegular size:15]];
        [reviewHeadeLabel setText:[NSString stringWithFormat:@"%@ :",[delegate.languageDict objectForKey:@"review"]]];
        [reviewHeadeLabel setTextColor:headercolor];
        
        UIButton * editreivew = [UIButton buttonWithType:UIButtonTypeCustom];
        [editreivew setBackgroundColor:clearcolor];
        [editreivew setTitle:[delegate.languageDict objectForKey:@"editreview"] forState:UIControlStateNormal];
        [editreivew setTitle:[delegate.languageDict objectForKey:@"editreview"] forState:UIControlStateSelected];
        [editreivew.titleLabel setFont:[UIFont fontWithName:appFontRegular size:15]];
        [editreivew.titleLabel setAdjustsFontSizeToFitWidth:YES];
        [editreivew setTitleColor:headercolor forState:UIControlStateNormal];
        [editreivew setTitleColor:headercolor forState:UIControlStateSelected];
        [editreivew setFrame:CGRectMake((delegate.windowWidth-110),0,100,30)];
        [editreivew addTarget:self action:@selector(editreviewTapped:) forControlEvents:UIControlEventTouchUpInside];


        TPFloatRatingView * ratingView = [[TPFloatRatingView alloc]init];
        ratingView.emptySelectedImage = [[UIImage imageNamed:@"StarEmpty"] ez_tintedImageWithColor:graycolor];
        ratingView.fullSelectedImage = [[UIImage imageNamed:@"StarFull"] ez_tintedImageWithColor:Starcolor];
        ratingView.contentMode = UIViewContentModeScaleAspectFill;
        ratingView.maxRating = 5;
        ratingView.minRating = 0;
        ratingView.rating = [[[orderDetailArray objectAtIndex:0] objectForKey:@"rating"]floatValue];
        ratingView.editable = NO;
        ratingView.halfRatings = YES;
        ratingView.floatRatings = YES;
        
        
//        UILabel * ratingCount = [[[UILabel alloc]init]autorelease];
//        [ratingCount setText:[NSString stringWithFormat:@"(%@)",[[orderDetailArray objectAtIndex:0] objectForKey:@"rating"]]];
//        [ratingCount setFont:[UIFont fontWithName:appFontRegular size:15]];
//        [ratingCount setTextAlignment:NSTextAlignmentLeft];
//        [ratingCount setNumberOfLines:1];
//        [ratingCount setTextColor:headercolor];
//        [ratingCount setBackgroundColor:clearcolor];
        
        [ratingView setFrame:CGRectMake(20,30,80,15)];
//        [ratingCount setFrame:CGRectMake(105,32,35,15)];
        
        UILabel * titleLabel = [UILabel new];
        [titleLabel setFrame:CGRectMake(20,52,delegate.windowWidth-40,20)];
        [titleLabel setFont:[UIFont fontWithName:appFontRegular size:15]];
        [titleLabel setText:[[orderDetailArray objectAtIndex:0] objectForKey:@"review_title"]];
        [titleLabel setTextColor:headercolor];
        
        UILabel * describtionLabel = [UILabel new];
        
        NSString * describtionStr = [[orderDetailArray objectAtIndex:0] objectForKey:@"review_des"];

        CGSize size = [delegate.sizeMakeClass lableSuggetionSize:describtionStr font:[UIFont fontWithName:appFontRegular size:15] lableWidth:delegate.windowWidth-40 lableHeight:MAXFLOAT];
        [describtionLabel setFrame:CGRectMake(20,77,delegate.windowWidth-40,size.height)];

        [describtionLabel setFont:[UIFont fontWithName:appFontRegular size:15]];
        [describtionLabel setText:describtionStr];
        [describtionLabel setNumberOfLines:0];
        [describtionLabel setTextColor:headercolor];
        
        NSLog(@"%@",[[orderDetailArray objectAtIndex:0] objectForKey:@"created_date"]);

        
        double unixTimeStamp1 = [[[orderDetailArray objectAtIndex:0] objectForKey:@"created_date"] doubleValue];
        NSTimeInterval _interval=unixTimeStamp1;
        NSDate *date1 = [NSDate dateWithTimeIntervalSince1970:_interval];
        NSDateFormatter *_formatter=[[NSDateFormatter alloc]init];
        [_formatter setLocale:[NSLocale currentLocale]];
        [_formatter setDateFormat:@"MMM dd yyyy"];
        NSString *_date=[self changeMonth:[_formatter stringFromDate:date1]];
        NSLog(@"%@",_date);

        
        NSString * boughtText = [NSString stringWithFormat:@"%@ %@",[delegate.languageDict objectForKey:@"on"],_date];

        UILabel * boughtlabel = [[[UILabel alloc]init]autorelease];
        [boughtlabel setText:boughtText];
        [boughtlabel setFont:[UIFont fontWithName:appFontRegular size:15]];
        [boughtlabel setTextAlignment:NSTextAlignmentLeft];
        [boughtlabel setNumberOfLines:1];
        [boughtlabel setTextColor:headercolor];
        [boughtlabel setBackgroundColor:clearcolor];
        [boughtlabel setFrame:CGRectMake(20,describtionLabel.frame.size.height+describtionLabel.frame.origin.y+2,delegate.windowWidth-40,20)];

        UILabel * lineLbl = [[[UILabel alloc]init]autorelease];
        [lineLbl setFrame:CGRectMake(0,boughtlabel.frame.size.height+boughtlabel.frame.origin.y+7,delegate.windowWidth,7)];
        [lineLbl setBackgroundColor:BackGroundColor];


        [contentView addSubview:lineLbl];
        [contentView addSubview:reviewHeadeLabel];
        [contentView addSubview:ratingView];
//        [contentView addSubview:ratingCount];
        [contentView addSubview:editreivew];
        [contentView addSubview:titleLabel];
        [contentView addSubview:describtionLabel];
        [contentView addSubview:boughtlabel];

        [contentView setFrame:CGRectMake(0,50, delegate.windowWidth,boughtlabel.frame.size.height+boughtlabel.frame.origin.y+30)];

    }
    [cell.contentView setBackgroundColor:BackGroundColor];
    [cell.contentView addSubview:contentView];
    
    return cell;
}


#pragma mark TableViewDelegate
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
}

#pragma  mark - Repromote product
-(void)writereviewTapped:(id)sender
{
    NSMutableArray * reviewArray = [[NSMutableArray alloc]initWithCapacity:0];

    [reviewArray addObject:[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]];
    [reviewArray addObject:[[[orderDetailArray objectAtIndex:0] objectForKey:@"orderitems"] objectForKey:@"seller_id"]];
    [reviewArray addObject:@"0"];
    [reviewArray addObject:@"0"];
    [reviewArray addObject:@""];
    [reviewArray addObject:@""];
    [reviewArray addObject:[[orderDetailArray objectAtIndex:0] objectForKey:@"orderid"]];
    WriteReviewPage * writeReviewObj = [[WriteReviewPage alloc]initWithNibName:@"WriteReviewPage" bundle:nil];
    [writeReviewObj reviewDetails:reviewArray editflag:YES];
    [self.navigationController pushViewController:writeReviewObj animated:NO];

    
}
-(void)editreviewTapped:(id)sender
{
    //    -(void)updatereview:(NSString *)api_username :(NSString *)api_password :(NSString *)user_id :(NSString *)seller_id :(NSString *)review_id :(NSString *)rating :(NSString *)review_title :(NSString *)review_des :(NSString *)order_id ;
    
//    [itemsDict setObject:review_id forKey:@"review_id"];
//    [itemsDict setObject:rating forKey:@"rating"];
//    [itemsDict setObject:review_title forKey:@"review_title"];
//    [itemsDict setObject:review_des forKey:@"review_des"];
    
    NSMutableArray * reviewArray = [[NSMutableArray alloc]initWithCapacity:0];
    [reviewArray addObject:[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]];
    [reviewArray addObject:[[[orderDetailArray objectAtIndex:0] objectForKey:@"orderitems"] objectForKey:@"seller_id"]];
    [reviewArray addObject:[[orderDetailArray objectAtIndex:0] objectForKey:@"review_id"]];
    [reviewArray addObject:[[orderDetailArray objectAtIndex:0] objectForKey:@"rating"]];
    [reviewArray addObject:[[orderDetailArray objectAtIndex:0] objectForKey:@"review_title"]];
    [reviewArray addObject:[[orderDetailArray objectAtIndex:0] objectForKey:@"review_des"]];
    [reviewArray addObject:[[orderDetailArray objectAtIndex:0] objectForKey:@"orderid"]];


    
    WriteReviewPage * writeReviewObj = [[WriteReviewPage alloc]initWithNibName:@"WriteReviewPage" bundle:nil];
    [writeReviewObj reviewDetails:reviewArray editflag:YES];
    [self.navigationController pushViewController:writeReviewObj animated:YES];
    
    //

    
}
- (IBAction)chatBtnTapped:(id)sender {
    [delegate.receiverdataArray replaceObjectAtIndex:0 withObject:[NSString stringWithFormat:@"%@",[[[orderDetailArray objectAtIndex:0] objectForKey:@"orderitems"] objectForKey:@"seller_id"]]];
    [delegate.receiverdataArray replaceObjectAtIndex:1 withObject:[NSString stringWithFormat:@"%@",[[[orderDetailArray objectAtIndex:0] objectForKey:@"orderitems"] objectForKey:@"seller_username"]]];
    [delegate.receiverdataArray replaceObjectAtIndex:2 withObject:[NSString stringWithFormat:@"%@",[[[orderDetailArray objectAtIndex:0] objectForKey:@"orderitems"] objectForKey:@"seller_img"]]];
    [delegate.receiverdataArray replaceObjectAtIndex:3 withObject:[NSString stringWithFormat:@"message"]];
    [delegate.receiverdataArray replaceObjectAtIndex:7 withObject:[NSString stringWithFormat:@"%@",[[[orderDetailArray objectAtIndex:0] objectForKey:@"orderitems"] objectForKey:@"seller_name"]]];
    
    MessageDetailPage * messageDetailPageObj = [[MessageDetailPage alloc]initWithNibName:@"MessageDetailPage" bundle:nil];
    //    [messageDetailPageObj setMessagedelegate:self];
    [messageDetailPageObj getChatId:delegate.receiverdataArray index:0 pageFrom:@"order"];
    [self.navigationController pushViewController:messageDetailPageObj animated:YES];
    [messageDetailPageObj release];

}

-(void)loadorderDetailValues:(NSMutableArray*)orderArray :(NSString*)order_type
{
    type=order_type;
    orderDetailArray = [[NSMutableArray alloc] init];
    [orderDetailArray addObject:orderArray];
}

#pragma  mark - ParsingFunction

-(void)orderstatus:(NSString *)api_username api_password:(NSString *)api_password orderid:(NSString *)orderid chstatus:(NSString *)chstatus subject:(NSString *)subject message:(NSString *)message id:(NSString *)id shippingdate:(NSString *)shippingdate couriername:(NSString *)couriername courierservice:(NSString *)courierservice trackid:(NSString *)trackid notes:(NSString *)notes {
    [self performSelectorOnMainThread:@selector(startLoadig) withObject:nil waitUntilDone:YES];
    
    {
        //-(void)orderstatus:(NSString *)api_username :(NSString *)api_password :(NSString *)orderid :(NSString *)chstatus :(NSString *)subject :(NSString *)message :(NSString *)id :(NSString *)shippingdate :(NSString *)couriername :(NSString *)courierservice :(NSString *)trackid :(NSString *)notes ;

        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
        NSString *urlString = [NSString stringWithFormat:@"%@orderstatus",restSiteURL];
        NSURL *url = [NSURL URLWithString:urlString];
        NSString *userUpdate =[NSString stringWithFormat:@"%@&orderid=%@&chstatus=%@&subject=%@&message=%@id=%@&shippingdate=%@&couriername=%@&courierservice=%@&trackid=%@&notes=%@",restAuth,orderid,chstatus,subject,message,id,shippingdate,couriername,courierservice,trackid,notes];
        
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
                if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
                {
                    dispatch_async(dispatch_get_main_queue(), ^{

                    NSString * message = @"";

                        [self closePopup];
                        [self performSelectorInBackground:@selector(stopLoading) withObject:nil];
                            if([[[orderDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"cancelled"]){
                                [[orderDetailArray objectAtIndex:0] setObject:@"cancelled" forKey:@"status"];
                                message =[delegate.languageDict objectForKey:@"status_changed_to_cancelled"];
                                message = [NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"status_changed_to_cancelled"]];
                                [self barButtonFunction];
                            }else if([[[orderDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"pending"] || [[[orderDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"processing"]){
                                if(    [status isEqualToString: @"cancel"]){
                                    [[orderDetailArray objectAtIndex:0] setObject:@"cancelled" forKey:@"status"];
                                    message = [delegate.languageDict objectForKey:@"status_changed_to_cancelled"];
                                    
                                    [self barButtonFunction];
                                }
                            }else if([[[orderDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"paid"] || [[[orderDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"delivered"] || [[[orderDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"claimed"]){
                                message = [responseDictionary objectForKey:@"result"];
                                if([[[orderDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"claimed"]){
                                    [[orderDetailArray objectAtIndex:0] setObject:@"delivered" forKey:@"status"];
                                    time_t unixTime = (time_t) [[NSDate date] timeIntervalSince1970];
                                    [[orderDetailArray objectAtIndex:0] setObject:[NSString stringWithFormat:@"%ld",unixTime] forKey:@"deliverydate"];
//                                    message = [delegate.languageDict objectForKey:@"status_changed_to_delivered"];
                                }
                            }
                            else if([[[orderDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"shipped"]){
                                if( [status isEqualToString: @"claim"])
                                {
                                    [[orderDetailArray objectAtIndex:0] setObject:@"claimed" forKey:@"status"];
                                    
                                }
                                message=[delegate.languageDict objectForKey:@"status_changed_to_claimed"];
                                
                                
                                
                            }

                            else if([[[orderDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"shipped"] ){
                                
                                
                                [[orderDetailArray objectAtIndex:0] setObject:@"delivered" forKey:@"status"];
                                time_t unixTime = (time_t) [[NSDate date] timeIntervalSince1970];
                                [[orderDetailArray objectAtIndex:0] setObject:[NSString stringWithFormat:@"%ld",unixTime] forKey:@"deliverydate"];
                                message = [delegate.languageDict objectForKey:@"status_changed_to_delivered"];
                                
                            }
                        
                        UIAlertController * alert = [UIAlertController
                                                     alertControllerWithTitle:[delegate.languageDict objectForKey:@"Success"]
                                                     message:message
                                                     preferredStyle:UIAlertControllerStyleAlert];
                        UIAlertAction* yesButton = [UIAlertAction
                                                    actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                                    style:UIAlertActionStyleDefault
                                                    handler:^(UIAlertAction * action) {
                                                    }];
                        [alert addAction:yesButton];
                        [self presentViewController:alert animated:YES completion:nil];
                        
                    });
                    
                }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                    [HSUtility adminDisable];
                }else if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"false"]){
                    [self stopLoading];
                    UIAlertController * alert = [UIAlertController
                                                 alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
                                                 message:[responseDictionary objectForKey:@"result"]
                                                 preferredStyle:UIAlertControllerStyleAlert];
                    UIAlertAction* yesButton = [UIAlertAction
                                                actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                                style:UIAlertActionStyleDefault
                                                handler:^(UIAlertAction * action) {
                                                    [self backBtnClicked];
                                                }];
                    [alert addAction:yesButton];
                    [self presentViewController:alert animated:YES completion:nil];
                }else
                {
                    [self stopLoading];
                }
            }
        }];
        [dataTask resume];
    }
}



-(NSString *) changeMonth : (NSString *) date
{
    NSString * replacemnth=@"";
    replacemnth=[date stringByReplacingOccurrencesOfString:[date substringToIndex:3] withString:[delegate.languageDict objectForKey:[date substringToIndex:3]]];
    return replacemnth;
}

#pragma  mark - Dealloc and memory Warning

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
}

- (void)dealloc {
    [MainView release];
    [orderDetailTableview release];
    [footerView release];
    [chatsellerBtn release];
    [super dealloc];
}
@end
