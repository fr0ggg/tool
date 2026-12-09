-- AGLIO (stella E, potere): l'aura normale resta. In piu' mordi uno spicchio ("CRUNCH!", lo spicchio
-- sparisce a morsi) e cominci a RESPIRARE: a ogni inspirazione ("HHHH...") un anello verde d'avviso
-- si allarga attorno a te, poi l'alito esce come una nuvola che pulsa. Chi e' dentro si tappa il naso
-- ("BLEAH!") e viene spinto indietro; le creature evocate dai nemici scappano lontano a gambe levate.
-- Dopo tre respiri il gran finale: un rutto all'aglio a cono davanti a te ("HAAAA!").
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(150, 210, 90)
	local CLOVE = Color3.fromRGB(245, 240, 215)

	local function breathe(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, GREEN)
		local R0 = 11 * math.clamp(item.size or 1, 0.8, 1.5)
		-- lo spicchio davanti alla bocca, morso in tre colpi
		local clove = S.part({ shape = "Ball", size = Vector3.new(0.9, 1.3, 0.9), color = item.colors[1] or CLOVE, life = 1.2 })
		S.anim(0.8, function(a)
			if clove.Parent and u.root then
				local s = 1 - math.floor(a * 3) / 3 * 0.8
				clove.Size = Vector3.new(0.9, 1.3, 0.9) * s
				clove.CFrame = u.root.CFrame * CFrame.new(0.3, 1.2, -1.1)
			end
		end, function()
			S.remove(clove)
		end)
		S.say(u.model, "CRUNCH!", CLOVE, 0.7)

		-- ogni respiro e' piu' forte: la nuvola arriva piu' lontano
		local function puff(i)
			if not (u.alive and u.root) then
				return
			end
			local R = R0 + (i - 1) * 3
			local at = S.ground(G.pos(u))
			S.say(u.model, "HHHH...", c, 0.6)
			S.warn(at, R, 0.6, c)
			G.after(0.6, function()
				if not (u.alive and u.root) then
					return
				end
				local p = S.ground(G.pos(u))
				S.fx("cloud", { c = c, pos = p + UP * 2, r = R, time = 0.9 })
				S.show("ring", p, { c = c, r = R, n = 2 })
				local raw = G.targets(u.team, p, 40); print("DBG puff", i, R, #raw, raw[1] and raw[1].d, raw[1] and G.pos(raw[1].u).Y, p.Y)
				local _, list = S.hit(u, p, R, 4 * k, { knock = 35, fx = item.fx, bag = bag })
				for j = 1, #list do
					local o = list[j].u
					if o.isNpc then
						-- le creature evocate scappano lontano
						S.status(o, "confuse", 2, 1, u)
						local away = G.flatDir(p, G.pos(o))
						S.anim(1.2, function()
							if o.alive then
								G.pull(o, away * 0.9)
							end
						end)
						S.say(G.pos(o) + UP * 3, "AIUTO!", CLOVE, 0.8)
					else
						S.show("bubble", o, { tx = "BLEAH!", c = c })
					end
				end
			end, "aglio respiro " .. i)
		end

		S.seq({
			{ 0.1, function()
				puff(1)
			end },
			{ 1.0, function()
				puff(2)
			end },
			{ 1.9, function()
				puff(3)
			end },
			-- finale: rutto all'aglio a cono, mira bloccata all'avviso
			{ 3.0, function()
				if not (u.alive and u.root) then
					return
				end
				local d = S.dir(u, ps.aim)
				local from = G.pos(u)
				for i = 1, 3 do
					S.warn(S.ground(from + d * (i * 4.5)), 1.5 + i * 1.3, 0.7, c)
				end
				S.say(u.model, "HMMMPF...", c, 0.7)
				G.after(0.7, function()
					if not (u.alive and u.root) then
						return
					end
					S.show("label", from + d * 5 + UP * 5, { tx = "HAAAA!", c = c, size = 1.3 })
					S.fx("cone", { c = c, dir = d, from = from, range = 15 })
					S.show("smoke", from + d * 8, { c = c, n = 10, r = 6 })
					S.cone(u, from, d, 15, 70, 8 * k, { knock = 60, slow = 1.5, fx = item.fx, bag = bag })
				end, "aglio rutto")
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			breathe(ps, item)
		end,
	}
end
