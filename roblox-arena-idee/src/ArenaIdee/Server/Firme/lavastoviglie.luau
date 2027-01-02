-- LAVASTOVIGLIE (stella S, aura): gli spruzzi d'acqua tutto attorno restano. In piu' accanto a te sale una
-- lavastoviglie gigante: lo sportello si abbassa come un ponte levatoio e le GUIDE del cestello si allungano
-- per terra fino al nemico (i cerchi sono l'avviso). "CESTELLO IN FUGA!": il cestello pieno di piatti parte
-- sulle rotelle e lo investe, "TLINC TLINC!", torna indietro e riparte ancora piu' veloce: "ANCORA UN GIRO!".
-- Poi tutto rientra, lo sportello si chiude e sul display compare il programma ECO: "CI VEDIAMO TRA 3 ORE...".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(205, 210, 220)
	local WHITE = Color3.fromRGB(245, 245, 250)
	local RACK = Color3.fromRGB(120, 130, 145)
	local LED = Color3.fromRGB(90, 220, 255)

	local function lavaggio(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cS = item.colors[1] or STEEL
		local cW = item.colors[2] or WHITE
		local c = G.fxColor(item.fx, LED)
		local P = S.ground(G.pos(e))
		local B = S.ground(G.pos(u) + G.flatDir(G.pos(u), P) * 3.5)
		local d = G.flatDir(B, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local sd = Vector3.new(-d.Z, 0, d.X)
		local F = CFrame.lookAt(B, B + d)
		local front = B + d * 1.8
		local len = math.max(4, (P - front).Magnitude + 2)
		local L = 3.7
		local box = S.part({ size = Vector3.new(3.6, 3.8, 3.6), color = cS, mat = "Metal", life = L })
		local door = S.part({ size = Vector3.new(3.4, 3.2, 0.3), color = cW, life = L })
		local disp = S.part({ size = Vector3.new(2.4, 0.35, 0.1), color = c, neon = true, life = L })
		local rails = {
			S.part({ size = Vector3.new(0.25, 0.25, 1), color = RACK, mat = "Metal", life = L }),
			S.part({ size = Vector3.new(0.25, 0.25, 1), color = RACK, mat = "Metal", life = L }),
		}
		local rack = S.part({ size = Vector3.new(2.8, 0.25, 2.8), color = RACK, mat = "Metal", life = L })
		local plates = {}
		for i = 1, 3 do
			plates[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 2, 2), color = cW, life = L })
		end
		-- rise: fuori da terra; door: sportello (0 chiuso, 1 giu'); rl: guide allungate; x: cestello sulle guide
		local st = { rise = 0, door = 0, rl = 0, x = 0, hop = 0 }
		S.loop(function(dt, t)
			if not box.Parent then
				return false
			end
			local f = CFrame.new(UP * (-5 * (1 - st.rise))) * F
			box.CFrame = f * CFrame.new(0, 1.9, 0)
			disp.CFrame = f * CFrame.new(0, 3.5, -1.85)
			door.CFrame = f * CFrame.new(0, 0.3, -1.8) * CFrame.Angles(-math.pi / 2 * st.door, 0, 0) * CFrame.new(0, 1.6, 0)
			local rlen = math.max(0.1, st.rl * len)
			for i = 1, 2 do
				local s = (i == 1) and -1.1 or 1.1
				rails[i].Size = Vector3.new(0.25, 0.25, rlen)
				rails[i].CFrame = f * CFrame.new(s, 0.15, -1.2 - rlen / 2)
			end
			local rc = f * CFrame.new(0, 0.5 + st.hop, -st.x)
			rack.CFrame = rc
			for i = 1, 3 do
				local jig = st.hop > 0 and math.sin(t * 40 + i) * 0.25 or 0
				plates[i].CFrame = rc * CFrame.new(0, 1.1 + jig, (i - 2) * 0.8) * CFrame.Angles(0, math.pi / 2, 0)
			end
			return true
		end, L)
		S.anim(0.3, function(a)
			st.rise = S.ease.out(a)
		end)
		local function corsa(t, to, dmg, knock, up)
			local seen = {}
			local x0 = st.x
			local last = B + d * x0 + UP
			S.anim(t, function(a)
				st.x = x0 + (to - x0) * a
				st.hop = 0.3 * math.sin(a * math.pi)
				local p = B + d * st.x + UP
				S.sweep(u, last, p, 2.4, dmg * k, { knock = knock, up = up, fx = item.fx, bag = bag }, seen)
				last = p
			end, function()
				st.hop = 0
			end)
		end
		local function rientra(t)
			local x0 = st.x
			S.anim(t, function(a)
				st.x = x0 * (1 - a)
			end)
		end
		local far = (P - B).Magnitude + 1.5
		S.seq({
			{ 0.15, function()
				S.say(box, "CARICO COMPLETO!", c, 0.6)
				S.anim(0.35, function(a)
					st.door = S.ease.bounce(a)
				end)
			end },
			{ 0.4, function()
				S.anim(0.3, function(a)
					st.rl = S.ease.out(a)
				end)
				S.warn(P, 3.5, 0.6, c)
				S.warn((front + P) / 2, 2.5, 0.6, c)
			end },
			{ 0.6, function()
				S.say(rack, "CESTELLO IN FUGA!", cW, 0.6)
			end },
			{ 1.0, function()
				if u.alive then
					corsa(0.4, far, 5, 16, 0)
					S.show("label", P + UP * 5, { tx = "TLINC TLINC!", c = cW, size = 0.9 })
				end
			end },
			{ 1.4, function()
				rientra(0.4)
				S.warn(P, 3.8, 0.7, c)
			end },
			{ 1.75, function()
				S.say(rack, "ANCORA UN GIRO!", c, 0.5)
			end },
			{ 2.1, function()
				if u.alive then
					corsa(0.28, far + 1, 7, 24, 10)
					S.show("label", P + UP * 6, { tx = "TLANG!", c = c, size = 1.2 })
				end
			end },
			{ 2.45, function()
				rientra(0.3)
				S.anim(0.3, function(a)
					st.rl = 1 - a
				end)
			end },
			{ 2.8, function()
				S.anim(0.25, function(a)
					st.door = 1 - a
				end)
				S.show("holo", disp, { tx = "ECO 3:00", c = c, dur = 0.6 })
				S.say(box, "CI VEDIAMO TRA 3 ORE...", cW, 0.6)
			end },
			{ 3.15, function()
				for _, p in ipairs({ box, door, disp, rack, rails[1], rails[2], plates[1], plates[2], plates[3] }) do
					S.fade(p, 0.35)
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
			G.after(0.1, function()
				lavaggio(ps, item)
			end, "lavastoviglie")
		end,
	}
end
