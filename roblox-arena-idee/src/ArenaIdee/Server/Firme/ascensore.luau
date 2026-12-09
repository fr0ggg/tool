-- ASCENSORE (stella H, movimento): "DING!" e l'ascensore ti spara in alto come sempre. Ma intanto attorno
-- al nemico spunta da terra una cabina d'ascensore con le porte aperte e il display che lampeggia (il
-- cerchio d'avviso): "SI SALE!". Le porte si chiudono di colpo e lo schiacciano un po' ("CHIUSURA PORTE"),
-- poi la cabina schizza su col nemico dentro e lo lancia in aria: "ULTIMO PIANO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(175, 180, 190)
	local DARK = Color3.fromRGB(70, 72, 80)
	local LAMP = Color3.fromRGB(255, 190, 60)

	local function run(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, LAMP)
		local metal = item.colors[1] or STEEL
		local P, d, cab
		local st = { door = 1, lift = 0, rise = 0 }
		local function put()
			if not (cab and cab.back.Parent) then
				return
			end
			local cf = S.face(P + UP * (st.lift - 8 * (1 - st.rise)), d)
			cab.floor.CFrame = cf * CFrame.new(0, 0.15, 0)
			cab.back.CFrame = cf * CFrame.new(0, 3.6, 2.6)
			cab.left.CFrame = cf * CFrame.new(-2.6, 3.6, 0)
			cab.right.CFrame = cf * CFrame.new(2.6, 3.6, 0)
			cab.roof.CFrame = cf * CFrame.new(0, 7.3, 0)
			cab.lamp.CFrame = cf * CFrame.new(0, 7.3, -2.7)
			cab.dl.CFrame = cf * CFrame.new(-1.25 - 2.3 * st.door, 3.6, -2.6)
			cab.dr.CFrame = cf * CFrame.new(1.25 + 2.3 * st.door, 3.6, -2.6)
		end
		S.seq({
			{ 0.2, function()
				local e = S.enemy(u, 50)
				if not e then
					return
				end
				P = S.ground(G.pos(e))
				d = G.flatDir(P, G.pos(u))
				local function wallp(sx)
					return S.part({ size = sx, color = metal, mat = "Metal", life = 3 })
				end
				cab = {
					floor = S.part({ size = Vector3.new(5.6, 0.3, 5.6), color = DARK, mat = "DiamondPlate", life = 3 }),
					back = wallp(Vector3.new(5.6, 7, 0.3)),
					left = wallp(Vector3.new(0.3, 7, 5.6)),
					right = wallp(Vector3.new(0.3, 7, 5.6)),
					roof = wallp(Vector3.new(5.6, 0.3, 5.6)),
					lamp = S.part({ size = Vector3.new(2.2, 0.8, 0.2), color = c, neon = true, life = 3 }),
					dl = S.part({ size = Vector3.new(2.5, 7, 0.25), color = item.colors[2] or Color3.fromRGB(210, 210, 215), mat = "Metal", life = 3 }),
					dr = S.part({ size = Vector3.new(2.5, 7, 0.25), color = item.colors[2] or Color3.fromRGB(210, 210, 215), mat = "Metal", life = 3 }),
				}
				S.warn(P, 3.2, 0.8, c)
				S.anim(0.3, function(a)
					st.rise = S.ease.out(a)
					put()
				end)
				S.say(P + UP * 9, "DING! SI SALE!", c, 0.9)
				S.show("count", cab.lamp, { n = 3, tx = "SU!", c = c })
			end },
			-- le porte si chiudono
			{ 0.95, function()
				if not (cab and u.alive) then
					return
				end
				S.anim(0.15, function(a)
					st.door = 1 - a
					put()
				end)
				S.show("label", P + UP * 6, { tx = "CHIUSURA PORTE", c = c, size = 0.8 })
				S.hit(u, P, 3.2, 5 * k, { knock = 0, slow = 1.2, fx = item.fx, bag = bag })
				S.warn(P, 3.2, 0.6, c)
			end },
			-- la cabina schizza su
			{ 1.6, function()
				if not (cab and u.alive) then
					return
				end
				S.hit(u, P, 3.4, 9 * k, { knock = 5, up = 60, fx = item.fx, bag = bag })
				S.fx("jump", { pos = P, c = c })
				S.shake(P, 1)
				S.anim(0.45, function(a)
					st.lift = 26 * S.ease.inOut(a)
					put()
				end, function()
					if cab.lamp.Parent then
						S.show("label", cab.lamp.Position + UP * 2, { tx = "ULTIMO PIANO!", c = c, size = 1.2 })
						S.show("sparkle", cab.lamp, { c = c, n = 12 })
						st.door = 1
						put()
						for _, p in pairs(cab) do
							S.fade(p, 0.5)
						end
					end
				end)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			run(ps, item)
		end,
	}
end
