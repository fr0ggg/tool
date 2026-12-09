-- NPC (stella D, creature): le tre comparse normali restano. Ogni tanto una comparsa si ferma, saluta
-- con la mano e dice la sua frase fissa; sotto il nemico compare un cerchio (0,7 s). Chi resta nel
-- cerchio diventa anche lui una comparsa: un fumetto gli ripete la frase, cammina avanti e indietro
-- in linea retta e per un attimo non attacca. Poi si risveglia confuso: "EH? DOVE SONO?".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LINES = { "CIAO, AVVENTURIERO!", "BEL TEMPO OGGI, VERO?", "IO ABITO QUI DA SEMPRE." }
	local idx = 0

	local function greet(me, t, rec, line)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, Color3.fromRGB(120, 220, 255))
		local tp = S.ground(G.pos(t))
		S.hold(me, 2.6)
		S.pose(model, "ArmR", CFrame.Angles(0, 0, math.rad(150)), 0.2)
		S.say(model, line, Color3.new(1, 1, 1), 1.4)
		S.warn(tp, 3, 0.7, c)
		S.seq({
			{ 0.35, function()
				if model.Parent then
					S.pose(model, "ArmR", CFrame.Angles(0, 0, math.rad(120)), 0.15)
				end
			end },
			{ 0.7, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				if model.Parent then
					S.pose(model, "ArmR", CFrame.new(), 0.3)
				end
				local n, list = S.hit(me, tp, 3, 4 * k, { knock = 2, fx = item.fx, bag = rec })
				for i = 1, #list do
					local o = list[i].u
					S.status(o, "charm", 2, 1, me)
					S.show("bubble", o, { tx = line, c = c })
					S.show("tint", o, { c = c, dur = 2 })
					-- avanti e indietro in linea retta, come una comparsa
					local f = G.flatDir(G.pos(me), G.pos(o))
					local side = Vector3.new(-f.Z, 0, f.X)
					for j = 0, 2 do
						G.after(j * 0.6, function()
							if o.alive then
								G.knock(o, side * ((j % 2 == 0) and 22 or -22))
							end
						end, "comparsa")
					end
					G.after(2, function()
						if o.alive then
							S.status(o, "confuse", 1.2, 1, me)
							S.say(G.pos(o) + UP * 3, "EH? DOVE SONO?", Color3.new(1, 1, 1), 1.2)
							S.show("glyphs", o, { tx = "?", c = c, mode = "burst", n = 6 })
						end
					end, "risveglio")
				end
				if n > 0 then
					S.show("label", tp + UP * 5, { tx = "NPC!", c = c })
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			idx = idx % #LINES + 1
			local line = LINES[idx]
			u.special = {
				every = 7,
				range = 16,
				pause = 1.2,
				next = G.now() + 0.4 + idx * 0.9,
				fn = function(me, t)
					return greet(me, t, rec, line)
				end,
			}
		end,
	}
end
