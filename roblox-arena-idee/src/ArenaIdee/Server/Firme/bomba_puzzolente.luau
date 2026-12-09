-- BOMBA PUZZOLENTE (stella D, bomb): la bombetta verde rotola verso il nemico lasciando sbuffi di fumo e
-- si ferma... "pff...": niente, e' una bomba difettosa? "?". Macche'! Le spuntano due gambette e gli gira
-- attorno in punta di piedi, "TIP TIP TIP...", fino a nascondersi alle sue spalle (il cerchio verde e'
-- l'avviso). Poi salta su: "BU!", e scoppia in una grande nuvola verde che lo spinge via e lo fa girare
-- a vuoto, confuso, insieme a chi gli sta vicino.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(140, 200, 60)

	local function run(rec, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, GREEN)
		local R = math.clamp(((item.p and item.p.radius) or 14) * 0.5 * (item.size or 1), 6, 10)
		local bomb = S.model(item, { height = 2 })
		rec.props = { bomb }
		local start = S.ground(G.pos(u) + dir * 3)
		S.place(bomb, S.face(start, dir))
		S.say(bomb, "PSSS...", c, 0.6)
		S.seq({
			{ 0.25, function()
				if not (S.alive(rec) and bomb.Parent and u.alive) then
					return
				end
				-- rotola fumando verso il nemico (si ferma 3 passi prima)
				local e = S.enemy(u, 45)
				local goal = e and G.pos(e) or (start + dir * 18)
				local rd = G.flatDir(start, goal)
				if rd.Magnitude < 0.1 then
					rd = dir
				end
				local flat = Vector3.new(goal.X - start.X, 0, goal.Z - start.Z).Magnitude
				local stop = S.ground(start + rd * math.max(3, flat - 3))
				local puff = 0
				S.anim(0.7, function(a, dt)
					if not bomb.Parent then
						return
					end
					local p = start:Lerp(stop, S.ease.out(a))
					S.place(bomb, CFrame.lookAt(p + UP, p + UP + rd) * CFrame.Angles(-a * 12, 0, 0) * CFrame.new(0, -1, 0))
					puff = puff + (dt or 0.03)
					if puff > 0.18 then
						puff = 0
						S.fx("poof", { pos = p, r = 1, c = c })
					end
				end, function()
					if not (S.alive(rec) and bomb.Parent) then
						return
					end
					S.place(bomb, S.face(stop, rd))
					S.fx("poof", { pos = stop + UP, r = 0.8, c = c })
					S.say(bomb, "pff...", c, 0.5)
					S.show("glyphs", stop + UP * 2.5, { tx = "?", c = c, n = 2 })
				end)
				-- la bomba si mette in piedi e va alle spalle del nemico in punta di piedi
				S.seq({
					{ 1.3, function()
						if not (S.alive(rec) and bomb.Parent and u.alive) then
							return
						end
						local P = S.ground(e and e.alive and G.pos(e) or goal)
						local back = P + G.flatDir(stop, P) * 2.5
						if (back - P).Magnitude < 0.5 then
							back = P + rd * 2.5
						end
						local side = Vector3.new(-rd.Z, 0, rd.X)
						local walker = S.legs(bomb, { n = 2, len = 1.2, color = Color3.fromRGB(90, 70, 50), stride = 22 })
						S.say(bomb, "TIP TIP TIP...", c, 0.8)
						S.warn(P, R, 1.25, c)
						walker:go(P + side * 2.6, 14, function()
							walker:go(back, 14)
						end)
						S.seq({
							{ 1.25, function()
								if not (S.alive(rec) and u.alive) then
									return
								end
								walker:stop()
								local at = bomb.Parent and S.cf(bomb).Position or back
								S.remove(bomb)
								S.show("label", at + UP * 5, { tx = "BU!", c = c, size = 1.5 })
								S.fx("cloud", { pos = P, r = R, c = c, time = 2 })
								S.show("smoke", P, { c = c, n = 8, r = R * 0.7 })
								S.shake(P, 0.6)
								local _, list = S.hit(u, P, R, 10 * k, { knock = 18, up = 6, fx = item.fx, bag = rec })
								for i = 1, #(list or {}) do
									S.status(list[i].u, "confuse", 2.2, 1, u)
									S.show("glyphs", list[i].u, { tx = "?", c = c, n = 3 })
								end
							end },
						})
					end },
				})
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 5
			rec.expires = G.now() + 5
			run(rec, dir or S.dir(S.owner(rec)))
		end,
		onEnd = function(rec)
			for _, m in ipairs(rec.props or {}) do
				S.remove(m, 0.6)
			end
		end,
	}
end
