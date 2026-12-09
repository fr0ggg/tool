-- START (stella T, move): "pronti, partenza, via!" e scatti in avanti travolgendo tutti, come sempre. Ma
-- prima si fa una partenza come si deve: per terra si dipinge la corsia bianca fino al nemico, dietro ai
-- suoi piedi spuntano i BLOCCHI DI PARTENZA e accanto si alza l'asta del giudice con la bandierina verde.
-- "PRONTI..." la bandierina si alza, "PARTENZA..." trema lassu' (il cerchio e' l'avviso), "VIA!": giu' di
-- colpo! I blocchi scattano e lo sparano lungo la corsia, e tu parti in scatto dietro di lui. "PRIMO!"
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(245, 245, 245)
	local GREEN = Color3.fromRGB(60, 200, 90)
	local RED = Color3.fromRGB(200, 60, 50)
	local POLE = Color3.fromRGB(230, 230, 235)

	local function go(rec, spot, u)
		local item = rec.item
		local k = S.mul(item)
		local cG = item.colors[1] or GREEN
		local cW = item.colors[2] or WHITE
		local c = G.fxColor(item.fx, cG)
		local e = S.enemy(u, 60)
		local P = S.ground(e and G.pos(e) or spot)
		local O = S.ground(G.pos(u))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local sd = Vector3.new(-d.Z, 0, d.X)
		local L = 2.9
		local A, B = O + d * 1.5 + UP * 0.06, P + d * 8 + UP * 0.06
		local len = (B - A).Magnitude
		for i = -1, 1, 2 do
			local m = (A + B) / 2 + sd * i * 2.5
			S.part({ size = Vector3.new(0.3, 0.08, len), color = cW, neon = true, life = L, cf = CFrame.lookAt(m, m + d) })
		end
		S.part({ size = Vector3.new(5, 0.08, 0.4), color = cW, neon = true, life = L, cf = S.face(P - d * 0.6 + UP * 0.07, d) })
		-- blocchi di partenza: due cunei col piano inclinato verso la corsia
		local blk = {}
		for i = 1, 2 do
			blk[i] = S.part({ shape = "Wedge", size = Vector3.new(0.9, 1.1, 1.6), color = RED, mat = "Metal", life = L })
		end
		local st = { rise = 0, kick = 0, fa = math.rad(-70), wob = 0 }
		-- l'asta del giudice con la bandierina
		local Pf = P + sd * 5
		local pole = S.part({ size = Vector3.new(0.35, 6, 0.35), color = POLE, mat = "Metal", life = L })
		local stick = S.part({ size = Vector3.new(0.18, 0.18, 3), color = POLE, life = L })
		local flag = S.part({ size = Vector3.new(2.4, 1.5, 0.1), color = cG, mat = "Fabric", life = L })
		S.loop(function(dt, t)
			if not pole.Parent then
				return false
			end
			local r = st.rise
			for i = 1, 2 do
				local bp = P - d * (1.6 + st.kick) + sd * (i == 1 and -0.7 or 0.7) + UP * (0.55 * r - 0.6 * (1 - r))
				blk[i].CFrame = S.face(bp, d) * CFrame.Angles(-st.kick * 0.6, 0, 0)
			end
			local base = Pf + UP * (-6 + 6 * r)
			pole.CFrame = CFrame.new(base + UP * 3)
			local a = st.fa + math.sin(t * 40) * 0.08 * st.wob
			local v = d * math.cos(a) + UP * math.sin(a)
			local piv = base + UP * 6
			stick.CFrame = CFrame.lookAt(piv + v * 1.5, piv + v * 3)
			local fc = piv + v * 2.4 + sd * 1.25
			flag.CFrame = CFrame.fromMatrix(fc, sd, v)
			return S.alive(rec)
		end, L)
		S.anim(0.3, function(a)
			st.rise = S.ease.back(a)
		end)
		S.say(pole, "PRONTI...", cW, 0.6)
		S.seq({
			{ 0.6, function()
				if not S.alive(rec) then
					return
				end
				S.say(pole, "PARTENZA...", cG, 0.7)
				S.warn(P, 4.2, 0.7, c)
				st.wob = 1
				S.anim(0.25, function(a)
					st.fa = math.rad(-70) + math.rad(150) * S.ease.out(a)
				end)
			end },
			{ 1.3, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				st.wob = 0
				S.anim(0.12, function(a)
					st.fa = math.rad(80) - math.rad(150) * a
				end)
				S.show("label", P + UP * 6, { tx = "VIA!", c = cG, size = 1.5 })
				S.anim(0.12, function(a)
					st.kick = a * 1.2
				end)
				S.hit(u, P - d * 2, 4.5, 7 * k, { knock = 45, up = 14, fx = item.fx, bag = rec })
				S.fx("dash", { c = cG, model = u.model })
				pcall(S.base, u, item, { pos = P }, rec.ps)
			end },
			{ 2.0, function()
				if not u.alive then
					return
				end
				S.say(u.model, "PRIMO!", cG, 0.7)
				S.show("confetti", G.pos(u) + UP * 4, { c = cG, c2 = cW, n = 14 })
			end },
			{ 2.4, function()
				for _, p in ipairs({ pole, stick, flag, blk[1], blk[2] }) do
					S.fade(p, 0.35)
				end
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3
			rec.expires = G.now() + 3
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			G.after(0.2, function()
				if S.alive(rec) and u.alive and u.root then
					go(rec, spot, u)
				end
			end, "start")
		end,
	}
end
