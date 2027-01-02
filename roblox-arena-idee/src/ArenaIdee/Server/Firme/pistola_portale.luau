-- PISTOLA PORTALE (stella E, movimento): "PIU! PIU!" spari due anelli di luce bianca e argento che
-- restano in piedi: uno davanti a te e uno lontano, dietro al nemico (cerchio d'arrivo acceso). Ci passi
-- dentro e sbuchi dall'altro con un'onda d'urto. Per 4 s gli anelli restano aperti: tu li attraversi
-- avanti e indietro, ma anche i nemici che ci finiscono dentro vengono sparati fuori dall'altro, storditi
-- e confusi ("ZOING!"). Alla fine gli anelli si accartocciano su se stessi e scoppiano ("FZZT!").
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(245, 250, 255)
	local SILVER = Color3.fromRGB(190, 195, 205)

	local function ring(pos, face, c)
		local cf = S.face(pos + UP * 3.5, face) * CFrame.Angles(0, math.pi / 2, 0)
		local outer = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 0.2, 0.2), cf = cf, color = SILVER, mat = "Metal", life = 5.4 })
		local inner = S.part({ shape = "Cylinder", size = Vector3.new(0.45, 0.2, 0.2), cf = cf, color = c, neon = true, transp = 0.35, life = 5.4 })
		return { pos = pos, face = face, cf = cf, outer = outer, inner = inner }
	end
	local function move(t, p, face)
		if t.isNpc then
			t.pos = S.ground(p)
		elseif t.root then
			t.root.CFrame = CFrame.lookAt(S.ground(p) + UP * 3, S.ground(p) + UP * 3 + face)
		end
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 5.4
			rec.expires = G.now() + 5.4
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local c = G.fxColor(item.fx, WHITE)
			local rings = {}
			S.say(u.model, "PIU! PIU!", c, 0.8)
			local A = ring(S.ground(G.pos(u) + dir * 4), dir, c)
			S.fx("line", { from = G.pos(u) + UP, to = A.pos + UP * 3, c = c, w = 0.3 })
			rings[1] = A
			local cool = {}
			local size = 0
			S.loop(function(dt, t)
				if not S.alive(rec) or t > 5.3 then
					return false
				end
				for i = 1, #rings do
					local r = rings[i]
					local s = 6.5 * size
					r.outer.Size = Vector3.new(0.4, s + 0.6, s + 0.6)
					r.inner.Size = Vector3.new(0.45, s, s)
					r.inner.Transparency = 0.3 + math.sin(t * 8 + i) * 0.15
				end
				if #rings < 2 or size < 0.9 then
					return true
				end
				-- chi tocca un anello esce dall'altro
				local now = G.now()
				for i = 1, 2 do
					local r, o2 = rings[i], rings[3 - i]
					if u.alive and (now > (cool[u] or 0)) and (G.pos(u) - (r.pos + UP * 3)).Magnitude < 2.5 then
						cool[u] = now + 0.9
						S.fx("blink", { c = c, from = G.pos(u), to = o2.pos + UP * 3 })
						move(u, o2.pos + o2.face * 3, o2.face)
					end
					local list = S.targets(u.team, r.pos, 2.5)
					for j = 1, #list do
						local o = list[j].u
						if now > (cool[o] or 0) then
							cool[o] = now + 1.2
							move(o, o2.pos + o2.face * 3, o2.face)
							G.knock(o, o2.face * 40 + UP * 20)
							S.hitOne(u, o, 4 * k, { knock = 10, stun = 0.4, fx = item.fx, bag = rec })
							S.status(o, "confuse", 1, 1, u)
							S.show("label", o2.pos + UP * 6, { tx = "ZOING!", c = c, size = 0.7 })
						end
					end
				end
				return true
			end, 5.4)
			S.anim(0.3, function(a)
				size = S.ease.back(a)
			end)
			local exitBurst
			S.seq({
				-- secondo anello dietro al nemico: cerchio d'arrivo
				{ 0.25, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 70)
					local far = e and S.ground(G.pos(e) + G.flatDir(G.pos(u), G.pos(e)) * 6) or S.ground(G.pos(u) + dir * 40)
					local face = e and G.flatDir(far, G.pos(e)) or dir
					rings[2] = ring(far, face, c)
					exitBurst = S.ground(far + face * 3)
					S.fx("line", { from = G.pos(u) + UP, to = far + UP * 3, c = c, w = 0.3 })
					S.warn(exitBurst, 5, 0.75, c)
				end },
				-- ci passi dentro: onda d'urto all'uscita
				{ 1.0, function()
					if not (exitBurst and S.alive(rec) and u.alive and u.root) then
						return
					end
					local B = rings[2]
					cool[u] = G.now() + 1
					S.fx("blink", { c = c, from = G.pos(u), to = exitBurst + UP * 3 })
					move(u, exitBurst, B.face)
					S.flash(exitBurst + UP * 2, c, 6)
					S.hit(u, exitBurst, 5, 8 * k, { knock = 40, up = 10, fx = item.fx, bag = rec })
					S.show("ring", exitBurst, { c = c, r = 5 })
				end },
				-- gli anelli si accartocciano e scoppiano
				{ 4.2, function()
					for i = 1, #rings do
						S.warn(rings[i].pos, 4, 0.6, c)
					end
					S.say(rings[1].inner, "FZZT...", c, 0.6)
				end },
				{ 4.8, function()
					S.anim(0.3, function(a)
						size = 1 - a
					end)
					if not u.alive then
						return
					end
					for i = 1, #rings do
						S.hit(u, rings[i].pos, 4, 5 * k, { knock = 35, fx = item.fx, bag = rec })
						S.show("sparkle", rings[i].pos + UP * 3, { c = c, n = 10, r = 3 })
					end
				end },
			})
		end,
	}
end
