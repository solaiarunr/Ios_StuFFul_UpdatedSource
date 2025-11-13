//
//  TabViewController.m
//  JwellShop
//
//  Created by ixmmac5 on 05/01/12.
//  Copyright (c) 2012 __MyCompanyName__. All rights reserved.
//

#import "TabViewController.h"
#import "AppDelegate.h"
#import "HomePage.h"
#import "CategoryTab.h"
#import "welcomeScreen.h"
#import "MessagePage.h"
#import "PKImagePickerViewController.h"
#import "SideBarMenu.h"

@implementation TabViewController
@synthesize tabBarController;

- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) {    }
    return self;
}

#pragma mark - View lifecycle

- (void)viewDidLoad{
    [super viewDidLoad];
    [self setNeedsStatusBarAppearanceUpdate];
    //Appearance
    if (isAboveiOSVersion7)
    {
        self.edgesForExtendedLayout = UIRectEdgeNone;
    }
    [self.view setBackgroundColor:BackGroundColor];
    
    //Class Declaration
    delegate = (AppDelegate *)[[UIApplication sharedApplication] delegate];
    
    self.imagePicker = [[PKImagePickerViewController alloc]init];
    [_imagePicker.view setFrame:CGRectMake(0,0,delegate.windowWidth,delegate.windowHeight)];
    
    HomePage *homePageObj = [[HomePage alloc]init];
    MessagePage *messagePageObj = [[MessagePage alloc]initWithNibName:@"MessagePage" bundle:nil];
   // NewProfilePage *profilePageObj = [[NewProfilePage alloc]initWithNibName:@"NewProfilePage" bundle:nil];
    welcomeScreen*welcomeObj=[[welcomeScreen alloc]initWithNibName:@"welcomeScreen" bundle:nil];

//    [[UITabBar appearance] setBackgroundImage:[[UIImage alloc] init]];
//    [[UITabBar appearance] setShadowImage:[[UIImage alloc] init]];
    
   
    
    SideBarMenu * sideBarMenuObj = [[SideBarMenu alloc]initWithNibName:@"SideBarMenu" bundle:nil];
    
    CategoryTab *CategoryTabObj = [[CategoryTab alloc]initWithNibName:@"CategoryTab" bundle:nil];
//    AddProductDetails *addproductpage = [[AddProductDetails alloc]initWithNibName:@"AddProductDetails" bundle:nil];

    homeNavi = [[AHKNavigationController alloc] initWithRootViewController:homePageObj];
    messageNavi = [[AHKNavigationController alloc] initWithRootViewController:messagePageObj];
//    if ([[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]==NULL){
//        addProductNavi = [[AHKNavigationController alloc] initWithRootViewController:welcomeObj];
//    }else{
//        addProductNavi = [[AHKNavigationController alloc] initWithRootViewController:self.imagePicker];
//    }
    addProductNavi = [[AHKNavigationController alloc] initWithRootViewController:self.imagePicker];

    profileNavi = [[AHKNavigationController alloc] initWithRootViewController:sideBarMenuObj];
    CategoryNavi = [[AHKNavigationController alloc] initWithRootViewController:CategoryTabObj];
 
    [homeNavi.navigationBar setBarTintColor:AppThemeColor];
    [homeNavi.navigationBar setTranslucent:NO];
    [messageNavi.navigationBar setBarTintColor:AppThemeColor];
    [messageNavi.navigationBar setTranslucent:NO];
    [addProductNavi.navigationBar setBarTintColor:AppThemeColor];
    [addProductNavi.navigationBar setTranslucent:NO];
    [profileNavi.navigationBar setBarTintColor:AppThemeColor];
    [profileNavi.navigationBar setTranslucent:NO];
    [CategoryNavi.navigationBar setBarTintColor:AppThemeColor];
    [CategoryNavi.navigationBar setTranslucent:NO];
    
    NSArray *temp = [[NSArray alloc] initWithObjects:homeNavi,CategoryNavi,addProductNavi,messageNavi,profileNavi, nil];
    [tabBarController setViewControllers:temp animated:YES];
    [tabBarController setDelegate:self];
    [tabBarController.view setFrame:CGRectMake(0,0, delegate.windowWidth, delegate.windowHeight)];
    [self.view addSubview:tabBarController.view];
    [self setNeedsStatusBarAppearanceUpdate];
}
-(void) viewWillAppear:(BOOL)animated{
   //[delegate.tabViewControllerObj.tabBarController.view setFrame:CGRectMake(0,0, delegate.windowWidth, delegate.windowHeight)];
    [super viewWillAppear:animated];
}
- (void)tabBarController:(UITabBarController *)tabBarController didSelectViewController:(UIViewController *)viewController{
    NSLog(@"called tabbar %d",(int)[tabBarController selectedIndex]);
  /*  if ([[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]==NULL){
        if ((int)[tabBarController selectedIndex] != 1 ) {
            int selectedIndex = (int)[tabBarController selectedIndex];
            [delegate.tabViewControllerObj.tabBarController selectTab:0];
            if (selectedIndex != 0) {
                [self goToWelcomePage];
            }
        }else{
            [delegate.tabViewControllerObj.tabBarController selectTab:(int)[tabBarController selectedIndex]];
        }
    }else{
        if ((int)[tabBarController selectedIndex] == 2) {
            delegate.tabPostFrom = @"tab";
        }else{
            [delegate.tabViewControllerObj.tabBarController selectTab:(int)[tabBarController selectedIndex]];
        }
    } */
}

#pragma mark Redirect to Welcome Page
-(void) goToWelcomePage
{
    
    welcomeScreen*firstpageObj=[[welcomeScreen alloc]initWithNibName:@"welcomeScreen" bundle:nil];
    [firstpageObj setModalPresentationStyle:UIModalPresentationFullScreen];
    
    [self.view.window.rootViewController presentViewController:firstpageObj animated:YES completion:nil];
    
}

-(void)postProduct{
    delegate.editFlag = NO;
    delegate.editImageFlag=NO;
    [delegate.addProductPhotos removeAllObjects];
    UINavigationController * vc = [delegate.tabViewControllerObj.tabBarController.viewControllers objectAtIndex:delegate.tabID];
    
    @try {
        self.imagePicker.modalPresentationStyle = UIModalPresentationFullScreen;

        [vc pushViewController:self.imagePicker animated:NO];
    } @catch (NSException * ex) {
        //“Pushing the same view controller instance more than once is not supported”
        //NSInvalidArgumentException
        NSLog(@"Exception: [%@]:%@",[ex  class], ex );
        NSLog(@"ex.name:'%@'", ex.name);
        NSLog(@"ex.reason:'%@'", ex.reason);
        //Full error includes class pointer address so only care if it starts with this error
        NSRange range = [ex.reason rangeOfString:@"Pushing the same view controller instance more than once is not supported"];
        
        if ([ex.name isEqualToString:@"NSInvalidArgumentException"] &&
            range.location != NSNotFound) {
            //view controller already exists in the stack - just pop back to it
            [vc popToViewController:self.imagePicker animated:NO];
        } else {
            NSLog(@"ERROR:UNHANDLED EXCEPTION TYPE:%@", ex);
        }
    } @finally {
        //NSLog(@"finally");
    }
    
}
#pragma mark - Redirection

#pragma mark homePage
-(void) poptoHomeNavi
{
    [homeNavi popToRootViewControllerAnimated:NO];
    [self applyStatusTheme];
}

#pragma mark CategoryPage
-(void) poptoCategoryNavi
{
    [self applyStatusTheme];
    [CategoryNavi popToRootViewControllerAnimated:NO];
}

#pragma mark messagePage
-(void) poptoMessageNavi
{
    [self applyStatusTheme];
    [messageNavi popToRootViewControllerAnimated:NO];
}

#pragma mark profilePage
-(void) poptoProfileNavi
{
    [self applyStatusTheme];
    [profileNavi popToRootViewControllerAnimated:NO];
}

//- (BOOL)shouldAutorotateToInterfaceOrientation:(UIInterfaceOrientation)interfaceOrientation
//{
//    return (interfaceOrientation == UIInterfaceOrientationPortrait);
//}

#pragma  mark - Dealloc and memory Warning

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
}

- (void)dealloc {
    [super dealloc];
}
-(void)applyStatusTheme{

}
@end
