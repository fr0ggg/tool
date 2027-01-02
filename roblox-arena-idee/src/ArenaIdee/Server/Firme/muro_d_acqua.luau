-- MURO D'ACQUA (stella M, shield): la cascata che ti scende davanti e ferma ogni colpo resta. In piu' accanto
-- a te si alza una colonna d'acqua dove nuota una RANOCCHIA con la cuffia e gli occhialini: risale la cascata
-- a bracciate, "BRACCIATA! BRACCIATA!", arriva in cima, si mette in posa e "TUFFO CARPIATO!": vola girando
-- fino al nemico (cerchio d'avviso) e atterra di pancia, "SPANC!", con uno spruzzo che lo sbalza via.
-- Poi torna da te a saltelli: "CRA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WATER = Color3.fromRGB(80, 170, 240)
	local FROG = Color3.fromRGB(90, 200, 80)
	local CAP = Color3.fromRGB(240, 70, 120)
	local DARK = Color3.fromRGB(30, 30, 40)

	local function frog(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[1] or WATER)
		local cF = item.colors[3] or FROG
		local d = S.dir(u, ps.aim)
		local side = Vector3.new(-d.Z, 0, d.X)
		local B = S.ground(G.pos(u) + d * 2 + side * 5)
		local H = 8
		local T = 3.4
		local col = S.part({ size = Vector3.new(3.5, H, 1.2), cf = S.face(B + UP * H / 2, d), color = c, transp = 0.45, life = T })
		local body = S.part({ shape = "Ball", size = Vector3.new(1.5, 1.5, 1.5), color = cF, life = T })
		local cap = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = CAP, life = T })
		local gog = S.part({ size = Vector3.new(1.3, 0.35, 0.4), color = DARK, life = T })
		local legL = S.part({ size = Vector3.new(0.35, 0.35, 1.3), color = cF, life = T })
		local legR = S.part({ size = Vector3.new(0.35, 0.35, 1.3), color = cF, life = T })
		local st = { cf = S.face(B + UP * 0.8 - d * 0.7, -d), kick = 0, swim = true }
		S.loop(function(dt, t)
			if not body.Parent then
				return false
			end
			local cf = st.cf
			body.CFrame = cf
			cap.CFrame = cf * CFrame.new(0, 0.45, 0.1)
			gog.CFrame = cf * CFrame.new(0, 0.15, -0.65)
			local kk = st.swim and math.sin(t * 14) * 0.6 or 0.2
			legL.CFrame = cf * CFrame.new(-0.5, -0.3, 0.6) * CFrame.Angles(kk, 0.4, 0) * CFrame.new(0, 0, 0.5)
			legR.CFrame = cf * CFrame.new(0.5, -0.3, 0.6) * CFrame.Angles(-kk, -0.4, 0) * CFrame.new(0, 0, 0.5)
			return true
		end, T)
		S.fx("geyser", { c = c, pos = B, r = 2 })
		-- risale la cascata a bracciate (a pancia in su verso il cielo)
		local p0 = B + UP * 0.8 - d * 0.7
		S.anim(1.0, function(a)
			local p = p0 + UP * ((H - 1) * a)
			st.cf = S.face(p, -d) * CFrame.Angles(math.pi / 2, 0, math.sin(a * 20) * 0.2)
		end)
		S.show("label", B + UP * 3, { tx = "BRACCIATA!", c = c, size = 0.8 })
		G.after(0.5, function()
			S.show("label", B + UP * 6, { tx = "BRACCIATA!", c = c, size = 0.9 })
		end, "rana bracciata")
		G.after(1.0, function()
			if not (u.alive and body.Parent) then
				return
			end
			st.swim = false
			local top = B + UP * (H + 0.6)
			local e = S.enemy(u, 55)
			local P = S.ground(e and G.pos(e) or (G.pos(u) + d * 14))
			st.cf = S.face(top, G.flatDir(top, P))
			S.say(top + UP * 2.5, "TUFFO CARPIATO!", CAP, 0.9)
			S.warn(P, 4.5, 1.0, c)
			G.after(0.3, function()
				if not body.Parent then
					return
				end
				local f = G.flatDir(top, P)
				S.anim(0.7, function(a)
					local p = top:Lerp(P + UP * 0.8, a) + UP * (4 * a * (1 - a) * 6)
					st.cf = S.face(p, f) * CFrame.Angles(-a * math.pi * 2, 0, 0)
				end)
			end, "rana tuffo")
			G.after(1.02, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "SPANC!", c = c, size = 1.4 })
				S.fx("geyser", { c = c, pos = P, r = 4.5 })
				S.show("ring", P + UP * 0.2, { c = c, r = 5, dur = 0.5 })
				S.hit(u, P, 4.5, 10 * k, { knock = 18, up = 12, slow = 1, fx = item.fx, bag = bag })
			end, "rana spanc")
			G.after(1.25, function()
				if not body.Parent then
					return
				end
				local from = st.cf.Position
				local f = G.flatDir(from, B)
				S.anim(0.6, function(a)
					local p = from:Lerp(B + UP * 0.8, a) + UP * math.abs(math.sin(a * math.pi * 3)) * 2
					st.cf = S.face(p, f)
				end, function()
					S.say(body, "CRA!", cF, 0.5)
				end)
			end, "rana ritorno")
		end, "rana cima")
		G.after(T - 0.45, function()
			for _, p in ipairs({ col, body, cap, gog, legL, legR }) do
				S.fade(p, 0.4)
			end
		end, "rana fine")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				frog(ps, item)
			end, "muro d acqua")
		end,
	}
end
