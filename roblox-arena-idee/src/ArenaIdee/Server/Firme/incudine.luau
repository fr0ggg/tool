-- INCUDINE (stella D): "FIIIUUU..." dal cielo arriva un fischio e sul nemico si allarga un'ombra nera
-- (l'avviso). L'incudine cade e chi resta sotto finisce piantato nel terreno con le stelline che gli
-- girano in testa ("STONK!"). Poi l'incudine rimbalza "DOING!" ad arco sul nemico piu' vicino (un altro
-- cerchio) e ci ricade sopra, prima di affondare nel prato e sparire.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SHADOW = Color3.fromRGB(20, 20, 25)
	local STAR = Color3.fromRGB(255, 230, 80)
	local DIRT = Color3.fromRGB(120, 85, 50)

	local function drop(rec)
		local u = S.owner(rec)
		if not (u and u.alive) then
			return
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, STAR)
		local R = math.clamp(4.5 * (item.size or 1), 4, 8)
		local e = G.nearestEnemy(u.team, S.aim(u, rec.ps.aim, 60), 20) or S.enemy(u, 45)
		local at = e and S.ground(G.pos(e)) or S.front(u, 14, rec.ps.aim)
		local FALL = 1.2

		-- l'ombra che si allarga + il fischio
		local shadow = S.part({ size = Vector3.new(0.15, 1, 1), shape = "Cylinder", cf = CFrame.new(at + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2), color = SHADOW, transp = 0.7, life = FALL + 0.2 })
		S.anim(FALL, function(a)
			if shadow.Parent then
				local s = 1 + a * R * 2
				shadow.Size = Vector3.new(0.15, s, s)
				shadow.Transparency = 0.7 - 0.35 * a
			end
		end)
		S.warn(at, R, FALL, c)
		S.say(at + UP * 14, "FIIIUUU...", Color3.new(1, 1, 1), FALL)

		local anvil = S.model(item, { height = 2.6 * math.clamp(item.size or 1, 0.7, 2) })
		S.remove(anvil, 5)
		local top = at + UP * 45
		S.anim(FALL, function(a)
			if anvil.Parent then
				S.place(anvil, CFrame.new(top:Lerp(at, a * a)) * CFrame.Angles(0, a * 2, 0))
			end
		end, function()
			if not (anvil.Parent and u.alive and S.alive(rec)) then
				return
			end
			-- STONK: piantato nel terreno con le stelline
			S.fx("pit", { pos = at, r = R })
			S.shake(at, 1.4)
			S.show("label", at + UP * 5, { tx = "STONK!", c = c })
			local n, list = S.hit(u, at, R, 14 * k, { knock = 0, stun = 1.6, fx = item.fx, bag = rec })
			local hitSet = {}
			for i = 1, #list do
				local o = list[i].u
				hitSet[o] = true
				S.status(o, "glue", 1.6, 1, u)
				S.show("glyphs", G.pos(o) + UP * 3, { tx = "*", c = STAR, mode = "spin", n = 5, dur = 1.6 })
				S.part({ size = Vector3.new(0.6, 4.5, 4.5), shape = "Cylinder", cf = CFrame.new(S.ground(G.pos(o)) + UP * 0.3) * CFrame.Angles(0, 0, math.pi / 2), color = DIRT, mat = "Ground", life = 1.6 })
			end
			-- DOING! rimbalza sul nemico piu' vicino (un altro, se c'e')
			G.after(0.35, function()
				if not (anvil.Parent and u.alive and S.alive(rec)) then
					return
				end
				local foes = G.targets(u.team, at, 26)
				local nxt = nil
				for i = 1, #foes do
					if not hitSet[foes[i].u] then
						nxt = foes[i].u
						break
					end
				end
				nxt = nxt or (foes[1] and foes[1].u)
				local to = nxt and S.ground(G.pos(nxt)) or S.ground(at + S.dir(u) * 8)
				S.say(anvil, "DOING!", Color3.new(1, 1, 1), 0.8)
				S.warn(to, R * 0.8, 0.9, c)
				S.fly(anvil, at, to, 0.9, 12, function()
					if not (u.alive and S.alive(rec)) then
						return
					end
					S.fx("thud", { pos = to, r = R })
					S.show("label", to + UP * 4, { tx = "BONK!", c = c })
					S.hit(u, to, R * 0.8, 8 * k, { knock = 20, stun = 0.8, fx = item.fx, bag = rec })
					-- affonda nel prato e sparisce
					S.anim(0.8, function(a)
						if anvil.Parent then
							S.place(anvil, CFrame.new(to - UP * 3 * a))
						end
					end, function()
						S.remove(anvil)
					end)
				end, 1)
			end, "incudine rimbalza")
		end)
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 5
			rec.expires = G.now() + 5
			-- breve attesa: il bersaglio si sceglie quando e' davanti
			G.after(0.2, function()
				if S.alive(rec) then
					drop(rec)
				end
			end, "incudine")
		end,
	}
end
