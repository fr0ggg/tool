-- BORSA DEL POSTINO (stella Q, shoot): le lettere che inseguono il nemico partono come sempre. Al primo colpo e
-- poi ogni terzo, dietro al nemico spunta da terra il CASELLARIO dell'ufficio postale con le sue sei caselle:
-- "SMISTAMENTO!". Tre buste giganti escono dalla borsa e, passando proprio attraverso il nemico (il cerchio
-- avvisa ogni volta), si infilano ognuna nella sua casella: "SMISTA!". Poi "POSTA IN USCITA!": tutte e sei le
-- caselle sparano fuori le lettere insieme, dritte su di lui.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLUE = Color3.fromRGB(40, 80, 170)
	local YEL = Color3.fromRGB(250, 200, 40)
	local PAPER = Color3.fromRGB(250, 248, 238)
	local SLOT = Color3.fromRGB(35, 40, 60)

	local function bez(a, c, b, t)
		local m = 1 - t
		return a * (m * m) + c * (2 * m * t) + b * (t * t)
	end

	local function sort(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 45)
		if not (e and u.root) then
			return
		end
		w.postT = G.now() + 3.2
		local k = S.mul(item)
		local bag = { item = item }
		local cB = item.colors[1] or BLUE
		local cY = item.colors[2] or YEL
		local c = G.fxColor(item.fx, cY)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local R = P + d * 4.5
		local L = 3.2
		local board = S.part({ size = Vector3.new(4.6, 3.2, 0.6), color = cB, mat = "Wood", life = L })
		local slots = {}
		for i = 1, 6 do
			slots[i] = S.part({ size = Vector3.new(1.2, 1.1, 0.12), color = SLOT, life = L })
		end
		local st = { h = -2 }
		local function slotCF(i)
			local x = ((i - 1) % 3 - 1) * 1.45
			local y = (i <= 3) and 0.7 or -0.7
			return CFrame.lookAt(R + UP * st.h, R + UP * st.h - d) * CFrame.new(x, y, -0.32)
		end
		S.loop(function()
			if not board.Parent then
				return false
			end
			board.CFrame = CFrame.lookAt(R + UP * st.h, R + UP * st.h - d)
			for i = 1, 6 do
				slots[i].CFrame = slotCF(i)
			end
			return u.alive
		end, L)
		S.anim(0.3, function(a)
			st.h = -2 + 4.6 * S.ease.back(a)
		end)
		S.say(R + UP * 5.5, "SMISTAMENTO!", cY, 0.8)
		-- tre buste che passano attraverso il nemico e finiscono in casella
		local order = { 1, 5, 3 }
		for j = 1, 3 do
			local t0 = 0.25 + (j - 1) * 0.5
			G.after(t0, function()
				if u.alive then
					S.warn(P, 3, 0.6, c)
				end
			end, "postino avviso")
			G.after(t0 + 0.6, function()
				if not (u.alive and u.root) then
					return
				end
				local env = S.part({ size = Vector3.new(1.3, 0.1, 0.9), color = PAPER, life = 2.02 - t0 })
				local A = G.pos(u) + UP * 2
				local B = slotCF(order[j]).Position
				local C = (P + UP * 1.5) * 2 - (A + B) / 2
				local seen = {}
				local last = A
				S.anim(0.35, function(a)
					local p = bez(A, C, B, a)
					env.CFrame = CFrame.lookAt(p, p + (p - last + d * 0.01)) * CFrame.Angles(0, 0, a * 8)
					S.sweep(u, last, p, 2.2, 3 * k, { knock = 4, fx = item.fx, bag = bag }, seen)
					last = p
				end, function()
					env.CFrame = slotCF(order[j]) * CFrame.Angles(math.pi / 2, 0, 0)
					S.show("label", B + UP * 1.5, { tx = "SMISTA!", c = cY, size = 0.7 })
				end)
			end, "postino busta")
		end
		G.after(1.9, function()
			if not u.alive then
				return
			end
			S.say(R + UP * 5.5, "POSTA IN USCITA!", cB, 0.7)
			S.warn(P, 4, 0.7, c)
			S.show("glyphs", R + UP * 3, { tx = "@", c = cY, n = 4 })
		end, "postino uscita")
		G.after(2.6, function()
			if not u.alive then
				return
			end
			for i = 1, 6 do
				local from = slotCF(i).Position
				local env = S.part({ size = Vector3.new(1.3, 0.1, 0.9), color = PAPER, life = 0.7 })
				S.fly(env, from, P + UP * 1.5 + Vector3.new(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5) * 2, 0.2, 1, function()
					S.fade(env, 0.3)
				end, 2)
			end
			G.after(0.2, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "RECAPITO ESPRESSO!", c = cY, size = 1.1 })
				S.show("confetti", P + UP * 3, { c = PAPER, c2 = cY, n = 10 })
				S.hit(u, P, 4, 7 * k, { knock = 24, up = 10, fx = item.fx, bag = bag })
			end, "postino colpo")
		end, "postino raffica")
		G.after(3.0, function()
			S.fade(board, 0.2)
			for i = 1, 6 do
				S.fade(slots[i], 0.2)
			end
		end, "postino via")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.postT or 0) then
				return
			end
			G.after(0.1, function()
				sort(ps, item, w)
			end, "borsa_del_postino")
		end,
	}
end
