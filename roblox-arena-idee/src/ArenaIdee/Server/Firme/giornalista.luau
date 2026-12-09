-- GIORNALISTA (stella K, summon): il cronista col microfono attira i nemici come sempre. Ogni tanto alza il
-- taccuino e grida "EDIZIONE STRAORDINARIA!": attorno al nemico girano tre fogli di giornale con titoli
-- inventati ("PIOVONO POLPETTE!", "GATTO ELETTO CAPOCLASSE!"...), sempre piu' stretti (il cerchio e'
-- l'avviso). Poi "STOP ALLE ROTATIVE!": i fogli gli si incollano addosso tutti insieme, "SCOOP!", e lui
-- resta confuso a leggerli. Il cronista prende nota soddisfatto: "NOTIZIA DEL GIORNO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAPER = Color3.fromRGB(240, 236, 222)
	local INK = Color3.fromRGB(35, 35, 45)
	local BLUE = Color3.fromRGB(60, 110, 200)
	local TITLES = {
		"PIOVONO POLPETTE!",
		"GATTO ELETTO CAPOCLASSE!",
		"LUMACA BATTE IL RECORD!",
		"NUVOLA CHIEDE LE FERIE!",
		"PINGUINO APRE UN BAR!",
		"CAVOLO VINCE IL TALENT!",
	}

	local function scoop(me, t, rec)
		if rec.scoop or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cB = item.colors[2] or BLUE
		local c = G.fxColor(item.fx, cB)
		rec.scoop = true
		S.hold(me, 2.4)
		S.pose(me.model, "ArmR", CFrame.Angles(-1.6, 0, 0), 0.25)
		S.say(me.model, "EDIZIONE STRAORDINARIA!", cB, 0.9)
		local P = S.ground(G.pos(t))
		local M = G.pos(me)
		local pad = S.part({ size = Vector3.new(1.1, 1.5, 0.15), color = PAPER, life = 2.4, cf = CFrame.lookAt(M + UP * 2, P + UP * 2) * CFrame.new(1.2, 0, -1) })
		S.anim(1.2, function(a)
			if pad.Parent then
				pad.CFrame = CFrame.lookAt(M + UP * 2, P + UP * 2) * CFrame.new(1.2, math.sin(a * 40) * 0.08, -1) * CFrame.Angles(-0.5, 0, 0)
			end
		end)
		local cards, bars = {}, {}
		local first = math.random(1, #TITLES)
		for i = 1, 3 do
			cards[i] = S.part({ size = Vector3.new(2.6, 3.2, 0.1), color = PAPER, life = 2.6 })
			bars[i] = S.part({ size = Vector3.new(2.2, 0.5, 0.12), color = INK, life = 2.6 })
		end
		local st = { r = 7, rot = 0, y = 2.5 }
		S.loop(function(dt)
			if not cards[1].Parent then
				return false
			end
			st.rot = st.rot + (dt or 0.03) * (2 + 10 / math.max(st.r, 1))
			for i = 1, 3 do
				local a = st.rot + i * math.pi * 2 / 3
				local p = P + UP * st.y + Vector3.new(math.cos(a), 0, math.sin(a)) * st.r
				local cf = CFrame.lookAt(p, P + UP * st.y) * CFrame.Angles(0, 0, math.sin(a * 2) * 0.15)
				cards[i].CFrame = cf
				bars[i].CFrame = cf * CFrame.new(0, 1, -0.05)
			end
			return true
		end, 2.6)
		for i = 1, 3 do
			S.say(cards[i], TITLES[((first + i * 2) % #TITLES) + 1], INK, 1.4)
		end
		S.warn(P, 3.5, 1.5, c)
		S.anim(1.4, function(a)
			st.r = 7 - 4 * a
		end)
		S.seq({
			{ 1.3, function()
				S.say(me.model, "STOP ALLE ROTATIVE!", cB, 0.6)
			end },
			{ 1.45, function()
				S.anim(0.12, function(a)
					st.r = 3 - 2.2 * a
				end, function()
					if not (me.alive and S.alive(rec)) then
						return
					end
					S.show("label", P + UP * 6, { tx = "SCOOP!", c = cB, size = 1.4 })
					S.fx("pop", { c = PAPER, pos = P + UP * 2.5, r = 3 })
					local _, list = S.hit(me, P, 3.5, 8 * k, { knock = 8, stun = 0.4, fx = item.fx, bag = rec })
					for i = 1, #(list or {}) do
						S.status(list[i].u, "confuse", 1.6)
					end
				end)
			end },
			{ 2, function()
				S.say(me.model, "NOTIZIA DEL GIORNO!", cB, 0.8)
				S.pose(me.model, "ArmR", CFrame.new(), 0.3)
				for i = 1, 3 do
					S.fade(cards[i], 0.4)
					S.fade(bars[i], 0.4)
				end
			end },
			{ 2.5, function()
				rec.scoop = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 30,
				pause = 2.4,
				next = G.now() + 0.8,
				fn = function(me, t)
					return scoop(me, t, rec)
				end,
			}
		end,
	}
end
