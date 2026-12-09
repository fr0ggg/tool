-- SCALDAMUSCOLI (stella R, aura): l'aerobica a tutto volume che stordisce chi si avvicina resta. In piu'
-- accanto al nemico arrivano saltellando due GAMBE giganti con gli scaldamuscoli a righe e le scarpette,
-- e parte la lezione: "SU IL GINOCCHIO!", una gamba pesta a destra, l'altra a sinistra (ogni passo ha il suo
-- cerchietto). Poi "E... SALTELLO A STELLA!": le gambe saltano in alto, si aprono a forbice e ricadono
-- insieme sul cerchio grande, "TUM-TUM!". Alla fine: "OTTIMO RISCALDAMENTO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FUCHSIA = Color3.fromRGB(240, 60, 170)
	local LIME = Color3.fromRGB(170, 240, 60)
	local TIGHTS = Color3.fromRGB(60, 40, 90)
	local SHOE = Color3.fromRGB(245, 245, 245)

	local function go(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or FUCHSIA
		local c2 = item.colors[2] or LIME
		local c = G.fxColor(item.fx, c1)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.2
		local legs = {}
		for i = 1, 2 do
			local lg = { rings = {}, lift = 6, tilt = 0, foot = P + side * ((i == 1) and 1.6 or -1.6) - d * 0.4 }
			lg.top = S.part({ size = Vector3.new(1.5, 3.2, 1.5), color = TIGHTS, mat = "Fabric", life = L })
			lg.shoe = S.part({ size = Vector3.new(1.7, 1.1, 2.7), color = SHOE, life = L })
			for j = 1, 4 do
				lg.rings[j] = S.part({ shape = "Cylinder", size = Vector3.new(0.9, 2.1, 2.1), color = (j % 2 == 0) and c2 or c1, mat = "Fabric", life = L })
			end
			legs[i] = lg
		end
		S.loop(function(dt, t)
			if not legs[1].top.Parent then
				return false
			end
			for i = 1, 2 do
				local lg = legs[i]
				local cf = CFrame.lookAt(lg.foot + UP * lg.lift, lg.foot + UP * lg.lift - d) * CFrame.Angles(0, 0, lg.tilt)
				lg.shoe.CFrame = cf * CFrame.new(0, 0.55, 0.5)
				for j = 1, 4 do
					local wob = math.sin(t * 12 + j) * 0.05
					lg.rings[j].CFrame = cf * CFrame.new(0, 1.5 + (j - 1) * 0.85, 0) * CFrame.Angles(0, 0, math.pi / 2 + wob)
				end
				lg.top.CFrame = cf * CFrame.new(0, 6.3, 0)
			end
			return true
		end, L)
		-- le gambe scendono saltellando dal cielo
		S.anim(0.3, function(a)
			legs[1].lift = 6 * (1 - a)
			legs[2].lift = 6 * (1 - a)
		end)
		S.say(P + UP * 10, "SU IL GINOCCHIO!", c1, 0.8)
		local function step(i, at)
			local lg = legs[i]
			local F = lg.foot
			S.seq({
				{ at - 0.6, function()
					S.warn(F, 2.9, 0.6, c)
					S.anim(0.35, function(a)
						lg.lift = 3.5 * S.ease.out(a)
					end)
				end },
				{ at - 0.12, function()
					S.anim(0.12, function(a)
						lg.lift = 3.5 * (1 - a)
					end)
				end },
				{ at, function()
					if not u.alive then
						return
					end
					S.show("label", F + UP * 7, { tx = "TUM!", c = c2, size = 0.9 })
					S.fx("thud", { pos = F, r = 2.9 })
					S.hit(u, F, 2.9, 3 * k, { knock = 5, fx = item.fx, bag = bag })
				end },
			})
		end
		step(1, 0.9)
		step(2, 1.45)
		S.seq({
			{ 1.55, function()
				-- il salto a stella mira dove e' il nemico adesso (cerchio fermo da qui in poi)
				if e.alive and (S.ground(G.pos(e)) - P).Magnitude < 12 then
					P = S.ground(G.pos(e))
				end
				S.say(P + UP * 11, "E... SALTELLO A STELLA!", c2, 0.8)
				S.warn(P, 4.3, 0.95, c)
				for i = 1, 2 do
					local lg = legs[i]
					local s = (i == 1) and 1 or -1
					local f0 = lg.foot
					S.anim(0.85, function(a)
						lg.lift = 9 * math.sin(a * math.pi)
						lg.tilt = -s * 0.45 * math.sin(a * math.pi)
						lg.foot = f0:Lerp(P + side * s * 0.9, a)
					end)
				end
			end },
			{ 2.45, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 8, { tx = "TUM-TUM!", c = c1, size = 1.4 })
				S.fx("quake", { pos = P, r = 4.5 })
				S.shake(P, 0.5)
				S.hit(u, P, 4.3, 9 * k, { knock = 12, up = 20, fx = item.fx, bag = bag })
			end },
			{ 2.7, function()
				S.say(P + UP * 10, "OTTIMO RISCALDAMENTO!", c2, 0.6)
				for i = 1, 2 do
					S.fade(legs[i].top, 0.4)
					S.fade(legs[i].shoe, 0.4)
					for j = 1, 4 do
						S.fade(legs[i].rings[j], 0.4)
					end
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				go(ps, item)
			end, "scaldamuscoli")
		end,
	}
end
