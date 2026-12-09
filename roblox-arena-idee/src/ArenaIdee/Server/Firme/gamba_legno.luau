-- GAMBA DI LEGNO (stella G, aura): il pestone normale resta. In piu' davanti a te spunta un'asse lunga
-- in bilico su un barile, con la punta lontana appoggiata sotto il nemico (cerchio a terra: "OH ISSA!").
-- La gamba di legno gigante cala sulla tua estremita' dell'asse, "TOC!", e l'altra punta scatta in alto
-- come una catapulta: chi c'era sopra vola in aria, "HOPLA'!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(160, 110, 60)
	local DARK = Color3.fromRGB(100, 65, 35)

	local function seesaw(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cw = item.colors[1] or WOOD
		local cd = item.colors[2] or DARK
		local fxc = G.fxColor(item.fx, cw)
		local e = S.enemy(u, 30)
		local me = S.ground(G.pos(u))
		local dir = e and G.flatDir(me, G.pos(e)) or S.dir(u, ps.aim)
		if dir.Magnitude < 0.01 then
			dir = S.dir(u, ps.aim)
		end
		local far = e and S.ground(G.pos(e)) or S.ground(me + dir * 14)
		local near = S.ground(me + dir * 2.5)
		local L = math.clamp((far - near).Magnitude + 2, 10, 26)
		local M = near + dir * (L / 2 - 1)
		local h = 1.4
		local th = math.asin(math.min(0.9, h / (L / 2)))
		local tipFar = M + dir * (L / 2)
		local barrel = S.part({ shape = "Cylinder", size = Vector3.new(2.6, h * 1.6, h * 1.6), cf = S.face(M + UP * h * 0.8, dir), color = cd, mat = "Wood", life = 2.6 })
		local plank = S.part({ size = Vector3.new(2.4, 0.4, L), color = cw, mat = "WoodPlanks", life = 2.6 })
		local ang = -th
		local function placePlank()
			if plank.Parent then
				plank.CFrame = S.face(M + UP * h, dir) * CFrame.Angles(ang, 0, 0)
			end
		end
		placePlank()
		local nearEnd = M + UP * h - dir * (L / 2) * math.cos(th) + UP * (L / 2) * math.sin(th)
		S.warn(tipFar, 4, 0.9, fxc)
		S.say(u.model, "OH ISSA!", cw, 0.8)
		local peg = S.part({ shape = "Cylinder", size = Vector3.new(5, 1.2, 1.2), cf = CFrame.new(nearEnd + UP * 9) * CFrame.Angles(0, 0, math.pi / 2), color = cw, mat = "Wood", life = 2 })
		S.seq({
			{ 0.6, function()
				S.anim(0.3, function(a)
					if peg.Parent then
						peg.CFrame = CFrame.new(nearEnd + UP * (9 - 6.3 * a * a)) * CFrame.Angles(0, 0, math.pi / 2)
					end
				end)
			end },
			{ 0.9, function()
				S.say(nearEnd + UP * 4, "TOC!", cd, 0.5)
				S.fx("thud", { pos = S.ground(nearEnd), r = 2 })
				S.anim(0.12, function(a)
					ang = -th + 2 * th * S.ease.out(a)
					placePlank()
				end)
				if not u.alive then
					return
				end
				S.show("label", tipFar + UP * 5, { tx = "HOPLA'!", c = cw, size = 1.2 })
				S.show("props", tipFar + UP, { mode = "cube", c = cw, c2 = cd, n = 6, size = 0.4 })
				S.shake(tipFar, 0.8)
				S.hit(u, tipFar, 4, 10 * k, { knock = 12, up = 45, stun = 0.6, fx = item.fx, bag = bag })
			end },
			{ 1.6, function()
				S.fade(peg, 0.3)
				S.fade(plank, 0.6)
				S.fade(barrel, 0.6)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			seesaw(ps, item)
		end,
	}
end
