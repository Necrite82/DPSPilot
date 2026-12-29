-- Rotations of WoWSims Forever (MIT, see LICENSE-WoWSims.txt), commit 30d602a, unchanged.
-- Written by tools/build_lists.py: do not edit by hand.
local _, ns = ...
ns.lists = {}

-- ui/specs/priest/dps/defaults.siml
ns.lists.shadow = {
	["priorityList"] = {
		{
			["action"] = {
				["groupReference"] = {
					["groupName"] = "Cooldowns",
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 10894,
					},
				},
				["condition"] = {
					["variableRef"] = {
						["name"] = "swp_refresh",
					},
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 19280,
					},
				},
				["condition"] = {
					["not"] = {
						["val"] = {
							["dotIsActive"] = {
								["spellId"] = {
									["spellId"] = 19280,
								},
							},
						},
					},
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 10894,
					},
				},
				["condition"] = {
					["not"] = {
						["val"] = {
							["dotIsActive"] = {
								["spellId"] = {
									["spellId"] = 10894,
								},
							},
						},
					},
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 10947,
					},
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 1309636,
					},
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 19305,
					},
				},
				["condition"] = {
					["and"] = {
						["vals"] = {
							{
								["cmp"] = {
									["op"] = "OpGt",
									["lhs"] = {
										["unsupported"] = {},
									},
									["rhs"] = {
										["unsupported"] = {},
									},
								},
							},
							{
								["cmp"] = {
									["op"] = "OpGe",
									["lhs"] = {
										["spellTimeToReady"] = {
											["spellId"] = {
												["spellId"] = 10947,
											},
										},
									},
									["rhs"] = {
										["const"] = {
											["val"] = "4s",
										},
									},
								},
							},
						},
					},
				},
			},
		},
		{
			["action"] = {
				["strictSequence"] = {
					["actions"] = {
						{
							["castSpell"] = {
								["spellId"] = {
									["spellId"] = 14751,
								},
							},
						},
						{
							["castSpell"] = {
								["spellId"] = {
									["spellId"] = 18807,
								},
							},
						},
					},
				},
			},
		},
		{
			["action"] = {
				["castSpell"] = {
					["spellId"] = {
						["spellId"] = 18807,
					},
				},
			},
		},
	},
	["groups"] = {
		{
			["name"] = "Cooldowns",
			["actions"] = {
				{
					["action"] = {
						["castSpell"] = {
							["spellId"] = {
								["spellId"] = 1259823,
							},
						},
						["condition"] = {
							["variableRef"] = {
								["name"] = "gnome",
							},
						},
					},
				},
				{
					["action"] = {
						["castSpell"] = {
							["spellId"] = {
								["spellId"] = 1259799,
							},
						},
						["condition"] = {
							["variableRef"] = {
								["name"] = "night_elf",
							},
						},
					},
				},
				{
					["action"] = {
						["castSpell"] = {
							["spellId"] = {
								["spellId"] = 1277328,
							},
						},
						["condition"] = {
							["variableRef"] = {
								["name"] = "undead",
							},
						},
					},
				},
				{
					["action"] = {
						["castSpell"] = {
							["spellId"] = {
								["itemId"] = 0,
							},
						},
					},
				},
				{
					["action"] = {
						["castSpell"] = {
							["spellId"] = {
								["itemId"] = 0,
							},
						},
					},
				},
				{
					["action"] = {
						["castSpell"] = {
							["spellId"] = {
								["itemId"] = 0,
							},
						},
						["condition"] = {
							["variableRef"] = {
								["name"] = "mana_potion",
							},
						},
					},
				},
				{
					["action"] = {
						["castSpell"] = {
							["spellId"] = {
								["itemId"] = 0,
							},
						},
						["condition"] = {
							["variableRef"] = {
								["name"] = "elemental_potion",
							},
						},
					},
				},
				{
					["action"] = {
						["castSpell"] = {
							["spellId"] = {
								["itemId"] = 0,
							},
						},
						["condition"] = {
							["variableRef"] = {
								["name"] = "spellblasting_potion",
							},
						},
					},
				},
				{
					["action"] = {
						["autocastOtherCooldowns"] = {},
					},
				},
			},
		},
	},
	["valueVariables"] = {
		{
			["name"] = "elemental_potion",
			["value"] = {
				["and"] = {
					["vals"] = {
						{
							["targetIsMobType"] = {},
						},
						{
							["auraIsInactive"] = {
								["auraId"] = {
									["spellId"] = 1252558,
								},
							},
						},
						{
							["cmp"] = {
								["op"] = "OpGe",
								["lhs"] = {
									["remainingTime"] = {},
								},
								["rhs"] = {
									["const"] = {
										["val"] = "15s",
									},
								},
							},
						},
					},
				},
			},
		},
		{
			["name"] = "gnome",
			["value"] = {
				["and"] = {
					["vals"] = {
						{
							["spellIsKnown"] = {
								["spellId"] = {
									["spellId"] = 1259823,
								},
							},
						},
						{
							["and"] = {
								["vals"] = {
									{
										["gcdIsReady"] = {},
									},
									{
										["cmp"] = {
											["op"] = "OpGe",
											["lhs"] = {
												["dotRemainingTime"] = {
													["spellId"] = {
														["spellId"] = 10894,
													},
												},
											},
											["rhs"] = {
												["const"] = {
													["val"] = "8s",
												},
											},
										},
									},
									{
										["or"] = {
											["vals"] = {
												{
													["cmp"] = {
														["op"] = "OpGe",
														["lhs"] = {
															["dotRemainingTime"] = {
																["spellId"] = {
																	["spellId"] = 19280,
																},
															},
														},
														["rhs"] = {
															["const"] = {
																["val"] = "8s",
															},
														},
													},
												},
												{
													["cmp"] = {
														["op"] = "OpGe",
														["lhs"] = {
															["spellTimeToReady"] = {
																["spellId"] = {
																	["spellId"] = 19280,
																},
															},
														},
														["rhs"] = {
															["const"] = {
																["val"] = "8s",
															},
														},
													},
												},
											},
										},
									},
								},
							},
						},
					},
				},
			},
		},
		{
			["name"] = "inner_focus_rules",
			["value"] = {
				["and"] = {
					["vals"] = {
						{
							["not"] = {
								["val"] = {
									["spellIsReady"] = {
										["spellId"] = {
											["spellId"] = 10947,
										},
									},
								},
							},
						},
						{
							["cmp"] = {
								["op"] = "OpGe",
								["lhs"] = {
									["currentTime"] = {},
								},
								["rhs"] = {
									["const"] = {
										["val"] = "4.5s",
									},
								},
							},
						},
					},
				},
			},
		},
		{
			["name"] = "mana_potion",
			["value"] = {
				["or"] = {
					["vals"] = {
						{
							["and"] = {
								["vals"] = {
									{
										["cmp"] = {
											["op"] = "OpLe",
											["lhs"] = {
												["currentManaPercent"] = {},
											},
											["rhs"] = {
												["const"] = {
													["val"] = "25%",
												},
											},
										},
									},
									{
										["cmp"] = {
											["op"] = "OpEq",
											["lhs"] = {
												["numberTargets"] = {},
											},
											["rhs"] = {
												["const"] = {
													["val"] = "1",
												},
											},
										},
									},
								},
							},
						},
						{
							["and"] = {
								["vals"] = {
									{
										["cmp"] = {
											["op"] = "OpGe",
											["lhs"] = {
												["numberTargets"] = {},
											},
											["rhs"] = {
												["const"] = {
													["val"] = "2",
												},
											},
										},
									},
									{
										["cmp"] = {
											["op"] = "OpLe",
											["lhs"] = {
												["currentManaPercent"] = {},
											},
											["rhs"] = {
												["const"] = {
													["val"] = "50%",
												},
											},
										},
									},
								},
							},
						},
					},
				},
			},
		},
		{
			["name"] = "mf2",
			["value"] = {
				["cmp"] = {
					["op"] = "OpEq",
					["lhs"] = {
						["spellChanneledTicks"] = {
							["spellId"] = {
								["spellId"] = 18807,
							},
						},
					},
					["rhs"] = {
						["const"] = {
							["val"] = "2",
						},
					},
				},
			},
		},
		{
			["name"] = "mf3",
			["value"] = {
				["cmp"] = {
					["op"] = "OpEq",
					["lhs"] = {
						["spellChanneledTicks"] = {
							["spellId"] = {
								["spellId"] = 18807,
							},
						},
					},
					["rhs"] = {
						["const"] = {
							["val"] = "3",
						},
					},
				},
			},
		},
		{
			["name"] = "night_elf",
			["value"] = {
				["and"] = {
					["vals"] = {
						{
							["spellIsKnown"] = {
								["spellId"] = {
									["spellId"] = 1259799,
								},
							},
						},
						{
							["and"] = {
								["vals"] = {
									{
										["gcdIsReady"] = {},
									},
									{
										["cmp"] = {
											["op"] = "OpGe",
											["lhs"] = {
												["dotRemainingTime"] = {
													["spellId"] = {
														["spellId"] = 10894,
													},
												},
											},
											["rhs"] = {
												["const"] = {
													["val"] = "10s",
												},
											},
										},
									},
									{
										["or"] = {
											["vals"] = {
												{
													["cmp"] = {
														["op"] = "OpGe",
														["lhs"] = {
															["dotRemainingTime"] = {
																["spellId"] = {
																	["spellId"] = 19280,
																},
															},
														},
														["rhs"] = {
															["const"] = {
																["val"] = "10s",
															},
														},
													},
												},
												{
													["cmp"] = {
														["op"] = "OpGe",
														["lhs"] = {
															["spellTimeToReady"] = {
																["spellId"] = {
																	["spellId"] = 19280,
																},
															},
														},
														["rhs"] = {
															["const"] = {
																["val"] = "8s",
															},
														},
													},
												},
											},
										},
									},
								},
							},
						},
					},
				},
			},
		},
		{
			["name"] = "spellblasting_potion",
			["value"] = {
				["or"] = {
					["vals"] = {
						{
							["not"] = {
								["val"] = {
									["targetIsMobType"] = {},
								},
							},
						},
						{
							["and"] = {
								["vals"] = {
									{
										["cmp"] = {
											["op"] = "OpGe",
											["lhs"] = {
												["auraRemainingTime"] = {
													["auraId"] = {
														["spellId"] = 1252558,
													},
												},
											},
											["rhs"] = {
												["const"] = {
													["val"] = "60s",
												},
											},
										},
									},
									{
										["cmp"] = {
											["op"] = "OpGe",
											["lhs"] = {
												["remainingTime"] = {},
											},
											["rhs"] = {
												["const"] = {
													["val"] = "30s",
												},
											},
										},
									},
								},
							},
						},
					},
				},
			},
		},
		{
			["name"] = "swp_refresh",
			["value"] = {
				["not"] = {
					["val"] = {
						["dotIsActive"] = {
							["spellId"] = {
								["spellId"] = 10894,
							},
						},
					},
				},
			},
		},
		{
			["name"] = "troll",
			["value"] = {
				["spellIsKnown"] = {
					["spellId"] = {
						["spellId"] = 19312,
					},
				},
			},
		},
		{
			["name"] = "undead",
			["value"] = {
				["cmp"] = {
					["op"] = "OpLe",
					["lhs"] = {
						["currentMana"] = {},
					},
					["rhs"] = {
						["const"] = {
							["val"] = "2000",
						},
					},
				},
			},
		},
	},
}
