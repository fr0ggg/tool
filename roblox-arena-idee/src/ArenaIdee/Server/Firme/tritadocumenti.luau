-- TRITADOCUMENTI (stella I, force): il risucchio resta. Al primo colpo e poi ogni tre, accanto al nemico sale
-- dal pavimento un tritadocumenti gigante che si mangia un foglio "RISERVATO"... e si inceppa: tossicchia
-- sbuffi di carta ("INCEPPATO?"), trema, la spia rossa lampeggia. Ma e' uno SCHERZO: dalla fessura scatta
-- fuori un lungo SERPENTE A MOLLA fatto di striscioline piegate a fisarmonica, con due occhioni:
-- "SORPRESA!", SBOING!, e il nemico vola via. Il serpentello ondeggia, fa l'occhiolino e rientra.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BODY = Color3.fromRGB(60, 60, 70)
	local PAPER = Color3.fromRGB(250, 250, 240)
	local RED = Color3.fromRGB(230, 60, 50)
	local NS = 8

	local function prank(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, RED)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local M = S.ground(P + side * 6.5)
		local toP = G.flatDir(M, P)
		local L = 3.2
		local box = S.part({ size = Vector3.new(5, 4, 3), color = item.colors[1] or BODY, mat = "Metal", life = L })
		local slot = S.part({ size = Vector3.new(4.2, 0.3, 0.5), color = RED, neon = true, life = L })
		local roll = S.part({ shape = "Cylinder", size = Vector3.new(4.2, 0.7, 0.7), color = Color3.fromRGB(190, 190, 200), mat = "Metal", life = L })
		local coils = {}
		for i = 1, NS do
			coils[i] = S.part({ size = Vector3.new(1.8, 0.12, 1.4), color = (i % 2 == 0) and PAPER or (item.colors[2] or Color3.fromRGB(220, 220, 210)), transp = 1, life = L })
		end
		local eyeL = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = Color3.fromRGB(30, 30, 35), transp = 1, life = L })
		local eyeR = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = Color3.fromRGB(30, 30, 35), transp = 1, life = L })
		local st = { rise = 0, shake = 0, ext = 0, sway = 0, spin = 0 }
		S.loop(function(dt, t)
			if not box.Parent then
				return false
			end
			st.spin = st.spin + dt * 8
			local base = M + UP * (2 - 4.2 * (1 - st.rise)) + side * math.sin(t * 50) * 0.15 * st.shake
			local F = CFrame.lookAt(base, base + toP)
			box.CFrame = F
			slot.CFrame = F * CFrame.new(0, 2.05, -0.6)
			roll.CFrame = F * CFrame.new(0, 2.1, -0.2) * CFrame.Angles(st.spin, 0, 0)
			-- il serpente a molla: dalla fessura verso il nemico, a zig-zag
			local from = (F * CFrame.new(0, 2.2, -0.6)).Position
			local to = P + UP * 2.2 + side * st.sway
			local dv = to - from
			if dv.Magnitude < 0.1 then
				dv = toP
			end
			for i = 1, NS do
				local s = i / NS * st.ext
				local p = from:Lerp(to, s) + UP * (3 * math.sin(s * math.pi) * st.ext)
				coils[i].Transparency = (st.ext > 0.05) and 0 or 1
				coils[i].CFrame = CFrame.lookAt(p, p + dv) * CFrame.Angles((i % 2 == 0) and 0.5 or -0.5, 0, 0)
			end
			local tip = coils[NS].Position
			local face = CFrame.lookAt(tip, tip + toP)
			eyeL.Transparency = coils[NS].Transparency
			eyeR.Transparency = coils[NS].Transparency
			eyeL.CFrame = face * CFrame.new(-0.4, 0.45, 0)
			eyeR.CFrame = face * CFrame.new(0.4, 0.45, 0)
			return true
		end, L)
		S.anim(0.35, function(a)
			st.rise = S.ease.back(a)
		end)
		S.say(M + UP * 6, "BRRRRR...", RED, 0.6)
		local sheet = S.part({ size = Vector3.new(1.6, 0.08, 2.2), color = PAPER, life = 0.8 })
		S.say(sheet, "RISERVATO", RED, 0.6)
		S.fly(sheet, G.pos(u) + UP * 4, M + UP * 4.5, 0.5, 3, function()
			S.remove(sheet)
		end)
		S.seq({
			{ 0.55, function()
				st.shake = 1
				S.say(M + UP * 6, "INCEPPATO?", PAPER, 0.7)
				S.show("smoke", M + UP * 4.5, { c = PAPER, n = 4, r = 1.2 })
				S.warn(P, 3.5, 1.05, c)
			end },
			{ 1.05, function()
				slot.Color = Color3.new(1, 1, 1)
				S.show("smoke", M + UP * 4.5, { c = PAPER, n = 3, r = 1 })
			end },
			{ 1.3, function()
				slot.Color = RED
			end },
			{ 1.6, function()
				st.shake = 0
				S.anim(0.18, function(a)
					st.ext = S.ease.out(a)
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6, { tx = "SORPRESA!", c = RED, size = 1.3 })
					S.show("label", P + UP * 4, { tx = "SBOING!", c = PAPER, size = 1 })
					S.show("confetti", P + UP * 3, { c = PAPER, c2 = RED, n = 12 })
					S.hit(u, P, 3.5, 9 * k, { knock = 34, up = 12, stun = 0.4, fx = item.fx, bag = w })
				end)
			end },
			{ 1.85, function()
				S.anim(0.7, function(a)
					st.sway = math.sin(a * math.pi * 3) * 1.5 * (1 - a)
					st.ext = 1 - 0.12 * math.sin(a * math.pi * 4) * (1 - a)
				end)
			end },
			{ 2.4, function()
				if eyeR.Parent then
					S.say(eyeR, "HI HI!", PAPER, 0.4)
				end
				S.anim(0.3, function(a)
					st.ext = 1 - a
				end)
			end },
			{ 2.75, function()
				S.anim(0.4, function(a)
					st.rise = 1 - a
				end)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return
			end
			prank(ps, item, w)
		end,
	}
end
