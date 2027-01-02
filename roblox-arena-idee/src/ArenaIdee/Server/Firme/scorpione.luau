-- SCORPIONE (stella D): lo scorpione normale resta. Ogni tanto si pianta, carica la coda come una
-- molla ("TIC... TIC... TAC!") e punge tre volte di fila: ogni puntura ha il suo cerchietto viola.
-- Chi e' punto diventa viola e va al rallentatore. Finale: apre le chele ("CHELE!"), afferra chi ha
-- davanti e lo lancia all'indietro, sopra la propria schiena.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local VIOLET = Color3.fromRGB(170, 70, 220)
	local RED = Color3.fromRGB(200, 40, 40)

	local function sting(me, t, rec)
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, VIOLET)
		S.hold(me, 3.4)
		S.say(me.model, "TIC... TIC...", c, 0.9)
		S.pose(me.model, "Tail", CFrame.Angles(-0.9, 0, 0), 0.4)
		for n = 1, 3 do
			local t0 = 0.3 + (n - 1) * 0.6
			local P
			G.after(t0, function()
				if not (S.alive(rec) and me.alive and t.alive) then
					return
				end
				P = S.ground(G.pos(t))
				S.warn(P, 3, 0.5, c)
				S.pose(me.model, "Tail", CFrame.Angles(-1.3, 0, 0), 0.3)
			end, "carica")
			G.after(t0 + 0.5, function()
				if not (P and S.alive(rec) and me.alive) then
					return
				end
				S.pose(me.model, "Tail", CFrame.Angles(0.5, 0, 0), 0.08)
				S.fx("line", { from = me.pos + UP * 3, to = P + UP * 1.5, c = c, w = 0.25 })
				S.say(me.model, n == 3 and "TAC!" or "TIC!", c, 0.4)
				local _, list = S.hit(me, P, 3, 4 * k, { knock = 5, fx = item.fx, bag = rec })
				for i = 1, #list do
					local v = list[i].u
					S.status(v, "slow", 2.5, 0.5, me)
					S.show("tint", v, { c = VIOLET, dur = 2.5 })
				end
			end, "puntura")
		end
		-- finale: le chele
		G.after(2, function()
			if not (S.alive(rec) and me.alive) then
				return
			end
			S.pose(me.model, "Tail", CFrame.new(), 0.3)
			local f = me.facing or Vector3.new(0, 0, -1)
			local Q = S.ground(me.pos + f * ((me.radius or 2) + 2))
			S.say(me.model, "CHELE!", RED, 0.7)
			S.warn(Q, 3.5, 0.6, RED)
			G.after(0.6, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.fx("bite", { model = me.model, pos = Q + UP })
				local list = S.targets(me.team, Q, 3.5)
				local v = list[1] and list[1].u
				if v then
					S.hitOne(me, v, 7 * k, { knock = 0, fx = item.fx, bag = rec })
					G.knock(v, -f * 75 + UP * 70)
					S.show("label", Q + UP * 4, { tx = "VIA DI QUA!", c = RED, size = 0.8 })
				end
			end, "chele")
		end, "finale")
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 8,
				range = 14,
				pause = 3,
				fn = function(me, t)
					if not (S.alive(rec) and t and t.alive) then
						return false
					end
					sting(me, t, rec)
					return true
				end,
			}
		end,
	}
end
