-- TAGLIACARTE (stella K, melee): i colpi eleganti di tagliacarte restano. Al primo colpo e poi ogni
-- quattro: "POSTA PRIORITARIA!". Una BUSTA gigante cala dal cielo sul nemico (il cerchio avvisa) e lo imbusta,
-- la linguetta si chiude e arriva il timbro di ceralacca: "IMBUSTATO!". Poi un tagliacarte enorme scorre
-- lungo il bordo in alto, "ZAC!": la busta si apre in due, la lettera schizza fuori e lo spinge via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAPER = Color3.fromRGB(250, 245, 230)
	local WAX = Color3.fromRGB(200, 30, 40)
	local SILVER = Color3.fromRGB(205, 210, 220)
	local GOLD = Color3.fromRGB(230, 185, 60)
	local W, H, T = 6, 6.6, 2.6

	local function posta(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		w.tagBusy = G.now() + 3
		local k = S.mul(item)
		local cS = item.colors[1] or SILVER
		local cH = item.colors[2] or GOLD
		local c = G.fxColor(item.fx, WAX)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local rt = Vector3.new(-d.Z, 0, d.X)
		local face = S.face(P, d)
		local L = 2.8
		local env = S.part({ size = Vector3.new(W, H, T), color = PAPER, mat = "SmoothPlastic", transp = 0.15, life = L })
		local flap = S.part({ size = Vector3.new(W, 0.15, 2.4), color = Color3.fromRGB(235, 228, 205), mat = "SmoothPlastic", life = L })
		local st = { y = 13, flap = -1.5 }
		S.loop(function(dt, t)
			if not env.Parent then
				return false
			end
			local base = face * CFrame.new(0, st.y + H / 2, 0)
			env.CFrame = base
			if flap.Parent then
				flap.CFrame = base * CFrame.new(0, H / 2, T / 2) * CFrame.Angles(st.flap, 0, 0) * CFrame.new(0, 0, 1.2)
			end
			return true
		end, L)
		S.say(u.model, "POSTA PRIORITARIA!", c, 0.7)
		S.warn(P, 3, 0.75, c)
		S.anim(0.75, function(a)
			st.y = 13 * (1 - a * a)
		end)
		S.seq({
			{ 0.75, function()
				if not u.alive then
					return
				end
				S.fx("thud", { pos = P, r = 3 })
				S.anim(0.2, function(a)
					st.flap = -1.5 + 3 * a
				end)
				S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1.3, 1.3), color = WAX, mat = "SmoothPlastic", life = 1.2, cf = face * CFrame.new(0, H - 2.2, T / 2 + 0.25) * CFrame.Angles(0, math.pi / 2, 0) })
				S.show("label", P + UP * (H + 2), { tx = "IMBUSTATO!", c = WAX, size = 1 })
				S.hit(u, P, 3, 3 * k, { knock = 0, stun = 1.1, fx = item.fx, bag = w })
			end },
			{ 0.9, function()
				S.warn(P, 4, 0.8, c)
				local blade = S.part({ size = Vector3.new(3.4, 0.15, 0.7), color = cS, mat = "Metal", life = 1.3 })
				local grip = S.part({ size = Vector3.new(1.4, 0.45, 0.5), color = cH, mat = "Metal", life = 1.3 })
				local top = P + UP * (H + 0.3)
				S.say(grip, "CON ELEGANZA...", cH, 0.5)
				S.anim(0.6, function(a)
					local x = -W * 0.9 + W * 1.8 * S.ease.inOut(a)
					local cf = S.face(top + rt * x, rt)
					blade.CFrame = cf * CFrame.Angles(0, math.pi / 2, 0)
					grip.CFrame = cf * CFrame.new(0, 0, 2.3) * CFrame.Angles(0, math.pi / 2, 0)
				end, function()
					S.fx("line", { from = top - rt * (W / 2), to = top + rt * (W / 2), c = cS, w = 0.2 })
					S.fade(blade, 0.3)
					S.fade(grip, 0.3)
				end)
			end },
			{ 1.7, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * (H + 3), { tx = "ZAC!", c = cS, size = 1.4 })
				S.fade(env, 0.35)
				S.fade(flap, 0.2)
				local letter = S.part({ size = Vector3.new(4, 5, 0.1), color = Color3.new(1, 1, 1), mat = "SmoothPlastic", life = 1.2, cf = face * CFrame.new(0, 3, 0) })
				S.fly(letter, P + UP * 3, P + UP * 9 + d * 2, 0.5, 2, function()
					S.fade(letter, 0.3)
				end, 2)
				S.show("confetti", P + UP * 4, { c = PAPER, c2 = WAX, n = 12 })
				S.hit(u, P, 4, 8 * k, { knock = 18, up = 12, fx = item.fx, bag = w })
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.tagBusy or 0) then
				return
			end
			posta(ps, item, w)
		end,
	}
end
