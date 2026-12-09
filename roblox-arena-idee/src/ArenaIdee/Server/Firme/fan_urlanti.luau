-- FAN URLANTI (stella P, summon): i sei fan scatenati corrono addosso ai nemici come sempre. Ma la capa
-- del fan club ha un cartello "SEI IL N.1!" e scambia il nemico per la star: "E' LUI! E' LUI!". Tutti i fan
-- alzano le braccia e lo lanciano in aria per festeggiarlo, "UNO!" "DUE!" "TRE!" (il cerchio rosa avvisa ogni
-- volta), sempre piu' in alto... poi guardano meglio: "OPS... NON E' LUI!", e nessuno lo riprende al volo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 120, 200)
	local CARD = Color3.fromRGB(255, 250, 235)

	-- tutti i fan del gruppo alzano (o abbassano) le braccia insieme
	local function arms(rec, up)
		local rot = up and CFrame.Angles(math.rad(-170), 0, 0) or CFrame.new()
		for i = 1, #rec.units do
			local f = rec.units[i]
			if f and f.alive and f.model and f.model.Parent then
				S.pose(f.model, "ArmL", rot, 0.15)
				S.pose(f.model, "ArmR", rot, 0.15)
			end
		end
	end

	local function party(me, t, rec, sign)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cP = item.colors[1] or PINK
		local c = G.fxColor(item.fx, cP)
		S.hold(me, 3.2)
		S.say(model, "E' LUI! E' LUI!", cP, 0.8)
		if sign and sign.Parent then
			S.say(sign, "SEI IL N.1!", Color3.fromRGB(200, 40, 120), 2.4)
		end
		S.show("confetti", t, { c = cP, n = 12 })
		-- tre lanci in aria, ognuno con il suo cerchio: il punto si blocca quando compare il cerchio
		local tosses = { { 0.7, "UNO!", 2, 10 }, { 1.4, "DUE!", 2, 14 }, { 2.1, "TRE!", 3, 20 } }
		for i = 1, 3 do
			local ts = tosses[i]
			local P
			G.after(ts[1] - 0.6, function()
				if t.alive and S.alive(rec) then
					P = S.ground(G.pos(t))
					S.warn(P, 3.6, 0.6, c)
					arms(rec, false)
				end
			end, "fan carica")
			G.after(ts[1], function()
				if not (P and S.alive(rec)) then
					return
				end
				arms(rec, true)
				S.show("label", P + UP * (6 + i), { tx = ts[2], c = cP, size = 0.8 + 0.15 * i })
				S.hit(me, P, 3.6, ts[3] * k, { knock = 0, up = ts[4], fx = item.fx, bag = rec })
			end, "fan lancio")
		end
		-- l'ultimo: nessuno lo prende
		local Q
		G.after(2.2, function()
			if t.alive and S.alive(rec) then
				Q = S.ground(G.pos(t))
				S.warn(Q, 4, 0.6, c)
				S.say(model, "OPS... NON E' LUI!", cP, 0.8)
				arms(rec, false)
			end
		end, "fan dubbio")
		G.after(2.8, function()
			if not (Q and S.alive(rec)) then
				return
			end
			S.fx("thud", { pos = Q, r = 3 })
			S.show("label", Q + UP * 6, { tx = "PATAPUNF!", c = Color3.fromRGB(255, 255, 255), size = 1.2 })
			S.show("smoke", Q, { c = Color3.fromRGB(230, 210, 230), n = 4 })
			S.hit(me, Q, 4, 7 * k, { knock = 8, stun = 0.6, fx = item.fx, bag = rec })
		end, "fan caduta")
		return true
	end

	return {
		onUnit = function(u, rec)
			-- la capa del fan club e' la prima: ha il cartello e fa il lancio
			if rec.units[1] ~= u or not u.model then
				return
			end
			local model = u.model
			local h = S.height(model)
			local life = math.max(2, (rec.expires or (G.now() + 12)) - G.now() + 0.5)
			local board = S.part({ size = Vector3.new(2.6, 1.3, 0.15), color = CARD, life = life })
			local stick = S.part({ size = Vector3.new(0.15, 1.6, 0.15), color = Color3.fromRGB(150, 110, 70), mat = "Wood", life = life })
			S.loop(function(dt, t)
				if not (model.Parent and board.Parent and u.alive) then
					S.remove(board)
					S.remove(stick)
					return false
				end
				local bob = math.abs(math.sin(t * 7)) * 0.4
				local cf = S.cf(model) * CFrame.new(0, h * 0.5 + 1.2 + bob, 0) * CFrame.Angles(0, 0, math.sin(t * 5) * 0.15)
				stick.CFrame = cf
				board.CFrame = cf * CFrame.new(0, 1.3, 0)
				return true
			end, life)
			S.say(board, "TI AMIAMO!", Color3.fromRGB(200, 40, 120), 1.5)
			u.special = {
				every = 7,
				range = 14,
				pause = 3,
				next = G.now() + 0.4,
				fn = function(me, t)
					return party(me, t, rec, board)
				end,
			}
		end,
	}
end
