-- TARANTOLA (stella F, evocazione): le tre tarantole corrono e mordono come sempre. A turno una si gira
-- di schiena, alza l'addome e lo strofina con le zampe ("FRR FRR..."): sopra il nemico si accende un
-- cerchio arancione e gli piove addosso una nuvoletta di peli pungenti. "PRUDE!": chi e' preso si gratta
-- tutto, rallenta, e il prurito lo pizzica ancora due volte ("GRATTA GRATTA!").
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ORANGE = Color3.fromRGB(255, 140, 40)
	local HAIR = Color3.fromRGB(120, 70, 30)

	local function itch(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		-- le tre tarantole fanno a turno: una nuvola alla volta
		if G.now() < (rec.tarantolaTurn or 0) then
			return false
		end
		rec.tarantolaTurn = G.now() + 2.2
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, ORANGE)
		local at = S.ground(G.pos(t))
		local dir = G.flatDir(me.pos, at)
		S.hold(me, 1.6)
		me.facing = -dir -- di schiena: i peli partono dall'addome
		S.say(model, "FRR FRR...", item.colors[2] or ORANGE, 0.8)
		S.warn(at, 4, 0.8, c)
		S.show("smoke", G.pos(me) + UP, { c = HAIR, n = 4 })
		S.seq({
			{ 0.3, function()
				if not (me.alive and model.Parent) then
					return
				end
				-- la nuvoletta di peli: aghetti che volano ad arco sul cerchio
				local from = G.pos(me) + UP * 1.5
				for i = 1, 6 do
					local off = Vector3.new(math.random() - 0.5, 0, math.random() - 0.5) * 5
					local hair = S.part({ size = Vector3.new(0.12, 0.12, 0.7), color = (i % 2 == 0) and c or HAIR, neon = i % 2 == 0, life = 0.8 })
					S.fly(hair, from, at + off + UP * 0.5, 0.5, 5, nil, 2)
				end
			end },
			{ 0.8, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("sparkle", at + UP, { c = c, n = 8 })
				local n, list = S.hit(me, at, 4, 4 * k, { knock = 4, slow = 1.8, fx = item.fx, bag = rec })
				for i = 1, math.min(#list, 3) do
					local o = list[i].u
					S.show("label", G.pos(o) + UP * 4, { tx = "PRUDE!", c = c })
					S.show("glyphs", o, { tx = "~", c = c, n = 5, mode = "orbit", dur = 1.4 })
					-- il prurito: due pizzichi ancora, con una scrollata confusa
					for j = 1, 2 do
						G.after(0.5 * j, function()
							if o.alive and S.alive(rec) then
								S.hitOne(me, o, 2 * k, { knock = 0, fx = item.fx, bag = rec })
								S.status(o, "confuse", 0.4, 1, me)
								S.show("bubble", o, { tx = "GRATTA GRATTA!", c = c, dur = 0.5 })
							end
						end, "tarantola prurito")
					end
				end
				if n == 0 and model.Parent then
					S.say(model, "TSK.", HAIR, 0.6)
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 6,
				range = 22,
				pause = 1.6,
				fn = function(me, t)
					return itch(me, t, rec)
				end,
			}
		end,
	}
end
