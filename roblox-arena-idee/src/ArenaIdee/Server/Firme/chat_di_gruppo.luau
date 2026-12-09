-- CHAT DI GRUPPO (stella O, summon): arriva tutto il gruppo ad aiutarti, come sempre. Ogni tanto uno
-- grida "TUTTI NEL GRUPPO!": tutti alzano il braccio e dalle loro teste volano fumetti di messaggi ("CIAO!",
-- "CHI C'E'?", "AHAHAH", "OK", "COMPITI?") che si impilano uno sull'altro dietro al nemico, in una torre
-- che traballa (striscia d'avviso). "TROPPI MESSAGGI!": la torre crolla in avanti come un domino e gli
-- frana addosso: "200 NON LETTI!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(90, 200, 120)
	local WHITE = Color3.fromRGB(245, 248, 250)
	local AZURE = Color3.fromRGB(120, 190, 255)
	local TEXTS = { "CIAO!", "CHI C'E'?", "AHAHAH", "OK", "COMPITI?", "?!?" }
	local NB = 6

	local function flood(me, t, rec)
		if not (t and t.alive and me.alive and S.alive(rec)) then
			return false
		end
		if G.now() < (rec.chatT or 0) then
			return false
		end
		rec.chatT = G.now() + 7
		local item = rec.item
		local k = S.mul(item)
		local cols = { item.colors[1] or GREEN, item.colors[2] or WHITE, item.colors[3] or AZURE }
		local c = G.fxColor(item.fx, cols[1])
		local P = S.ground(G.pos(t))
		local d = G.flatDir(G.pos(me), P)
		local T = P + d * 3.5
		local f = -d
		local base = CFrame.lookAt(T, T + f)
		local mates = {}
		for i = 1, #(rec.units or {}) do
			local m = rec.units[i]
			if m and m.alive and m.model then
				mates[#mates + 1] = m
			end
		end
		if #mates == 0 then
			mates[1] = me
		end
		S.hold(me, 2.6)
		S.say(me.model, "TUTTI NEL GRUPPO!", cols[1], 0.8)
		for i = 1, #mates do
			S.pose(mates[i].model, "ArmR", CFrame.Angles(math.rad(-160), 0, 0), 0.25)
		end
		-- land[i] = volo del fumetto (0..1), tilt = quanto pende la torre (0 = dritta, 1 = per terra)
		local L = 3.2
		local bubbles, from = {}, {}
		local st = { tilt = 0, wob = 0, land = {} }
		for i = 1, NB do
			bubbles[i] = S.part({ size = Vector3.new(4.2, 1.35, 0.9), color = cols[(i - 1) % 3 + 1], life = L })
			local m = mates[(i - 1) % #mates + 1]
			from[i] = G.pos(m) + UP * 3
			st.land[i] = 0
		end
		S.loop(function(dt, tt)
			if not bubbles[1].Parent then
				return false
			end
			local ang = st.tilt * math.pi / 2 + math.sin(tt * 11) * 0.06 * st.wob
			local tower = base * CFrame.Angles(-ang, 0, 0)
			for i = 1, NB do
				local slot = tower * CFrame.new(0, 0.75 + (i - 1) * 1.45, 0)
				local a = st.land[i]
				if a < 1 then
					local p = from[i]:Lerp(slot.Position, a) + UP * (4 * a * (1 - a) * 3)
					bubbles[i].CFrame = CFrame.lookAt(p, p + f)
				else
					bubbles[i].CFrame = slot
				end
			end
			return true
		end, L)
		for i = 1, NB do
			G.after(0.15 + i * 0.13, function()
				if not bubbles[i].Parent then
					return
				end
				S.anim(0.35, function(a)
					st.land[i] = a
				end, function()
					S.say(bubbles[i], TEXTS[i], cols[(i % 3) + 1], 0.9)
				end)
			end, "chat bolla")
		end
		S.seq({
			{ 1.1, function()
				st.wob = 1
				S.say(T + UP * 9, "TROPPI MESSAGGI!", c, 0.8)
				S.warn(P, 4, 1.05, c)
				S.warn(T + f * 7, 3, 1.05, c)
				for i = 1, #mates do
					if mates[i].model and mates[i].model.Parent then
						S.pose(mates[i].model, "ArmR", CFrame.new(), 0.3)
					end
				end
			end },
			{ 1.75, function()
				S.anim(0.4, function(a)
					st.tilt = a * a
					st.wob = 1 - a
				end)
			end },
			{ 2.15, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", P + UP * 5, { tx = "200 NON LETTI!", c = c, size = 1.3 })
				S.show("props", P + UP * 2, { mode = "cube", c = cols[1], c2 = cols[2], n = 12, size = 0.5 })
				S.shake(P, 1)
				S.line(me, T, T + f * 9, 2.6, 9 * k, { knock = 18, stun = 0.5, fx = item.fx, bag = rec })
				for i = 1, NB do
					S.fade(bubbles[i], 0.6)
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 4,
				range = 30,
				pause = 2.4,
				fn = function(me, t)
					return flood(me, t, rec)
				end,
			}
		end,
	}
end
