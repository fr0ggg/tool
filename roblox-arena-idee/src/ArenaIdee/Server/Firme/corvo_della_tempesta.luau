-- CORVO DELLA TEMPESTA (stella M, summon): i tre corvi neri volano sui nemici e portano la pioggia, come
-- sempre. Ogni tanto uno fa il METEOROLOGO: "ED ECCO IL METEO!", accanto al nemico spunta il cartellone
-- delle previsioni, il sole scivola via e arriva l'icona della nuvola. Sopra di lui si forma una nuvola
-- vera (il cerchio e' l'avviso): "PIOGGIA!", e "PLIC PLOC!" lo bagna e lo rallenta. Sul cartellone compare
-- il fulmine: "ALLERTA FULMINI!"... "ZZAP!". Poi torna il sole: "DOMANI SERENO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BOARD = Color3.fromRGB(40, 90, 170)
	local SUN = Color3.fromRGB(255, 210, 60)
	local CLOUD = Color3.fromRGB(90, 95, 120)
	local WATER = Color3.fromRGB(110, 180, 255)

	local function forecast(me, t, rec)
		if rec.meteoBusy or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		rec.meteoBusy = true
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, WATER)
		local cC = item.colors[2] or CLOUD
		local P = S.ground(G.pos(t))
		local d = G.flatDir(G.pos(me), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local B = P + side * 5 + UP * 4.5
		local face = CFrame.lookAt(B, B - d)
		local L = 2.8
		local board = S.part({ size = Vector3.new(4.5, 3.2, 0.3), color = BOARD, cf = face, life = L })
		local pole = S.part({ size = Vector3.new(0.4, 4.5, 0.4), color = Color3.fromRGB(80, 80, 90), mat = "Metal", life = L,
			cf = CFrame.new(B - UP * 3.5) })
		local sun = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = SUN, neon = true, life = L })
		local icon = S.part({ shape = "Ball", size = Vector3.new(2.2, 1.3, 0.5), color = Color3.new(1, 1, 1), transp = 1, life = L })
		local flash = S.part({ shape = "Wedge", size = Vector3.new(0.3, 1.8, 0.8), color = SUN, neon = true, transp = 1, life = L })
		local puffs = {}
		for i = 1, 3 do
			puffs[i] = S.part({ shape = "Ball", size = Vector3.new(3.4, 2.4, 3.4), color = cC, transp = 1, life = L })
		end
		-- sunX = il sole che scivola fuori/dentro, iconX = la nuvola sul cartellone, cloud = la nuvola vera
		local st = { sunX = 0, iconX = 4, cloud = 0 }
		S.loop(function(dt, tt)
			if not board.Parent then
				return false
			end
			sun.CFrame = face * CFrame.new(st.sunX, 0.2, -0.3)
			icon.CFrame = face * CFrame.new(st.iconX, 0.2, -0.3)
			flash.CFrame = face * CFrame.new(st.iconX + 0.2, -0.6, -0.35)
			for i = 1, 3 do
				local o = side * ((i - 2) * 2.2) + UP * (9 + math.sin(tt * 3 + i) * 0.2)
				puffs[i].CFrame = CFrame.new(P + o)
				puffs[i].Transparency = 1 - 0.85 * st.cloud
			end
			return S.alive(rec)
		end, L)
		S.hold(me, 2.4)
		S.say(me.model, "ED ECCO IL METEO!", WATER, 0.8)
		S.warn(P, 3.5, 0.95, c)
		S.seq({
			{ 0.3, function()
				icon.Transparency = 0
				S.anim(0.35, function(a)
					st.sunX = -4 * a
					st.iconX = 4 - 4 * S.ease.back(a)
				end)
				S.anim(0.5, function(a)
					st.cloud = a
				end)
			end },
			{ 0.55, function()
				S.say(board, "PIOGGIA!", Color3.new(1, 1, 1), 0.6)
			end },
			{ 0.95, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.show("glyphs", P + UP * 9, { tx = "|", c = WATER, n = 12, mode = "rain", r = 3 })
				S.show("label", P + UP * 6, { tx = "PLIC PLOC!", c = WATER, size = 1 })
				S.hit(me, P, 3.5, 3 * k, { knock = 0, slow = 1.5, fx = item.fx, bag = rec })
			end },
			{ 1.15, function()
				flash.Transparency = 0
				S.say(board, "ALLERTA FULMINI!", SUN, 0.7)
				S.warn(P, 3.2, 0.65, SUN)
			end },
			{ 1.8, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.fx("bolt", { big = true, c = SUN, from = P + UP * 9, to = P })
				S.flash(P + UP * 2, SUN, 7)
				S.show("label", P + UP * 7, { tx = "ZZAP!", c = SUN, size = 1.3 })
				S.hit(me, P, 3.2, 6 * k, { knock = 14, up = 8, stun = 0.5, fx = item.fx, bag = rec })
			end },
			{ 2.05, function()
				flash.Transparency = 1
				S.anim(0.3, function(a)
					st.iconX = -4 * a
					st.sunX = 4 - 4 * a
					st.cloud = 1 - a
				end)
				S.say(board, "DOMANI SERENO!", SUN, 0.6)
			end },
			{ 2.45, function()
				for _, p in ipairs({ board, pole, sun, icon }) do
					S.fade(p, 0.3)
				end
			end },
			{ 2.6, function()
				rec.meteoBusy = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 8,
				range = 34,
				pause = 2.4,
				next = G.now() + 0.6 + math.random() * 0.4,
				fn = function(me, t)
					return forecast(me, t, rec)
				end,
			}
		end,
	}
end
