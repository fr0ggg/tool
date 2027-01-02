-- CREMA SOLARE (stella G, buff): la protezione che fa scivolare i colpi resta. In piu' il flacone ti
-- galleggia accanto, prende la mira e "PROTEZIONE 50... IN FACCIA!": SPREMUTA! Un grosso schizzo di crema
-- vola ad arco sul nemico (cerchio d'avviso) e lo impacchetta in un bozzolo bianco tutto lucido:
-- "SPALMATO!", resta appiccicato. Poi la crema si secca, scricchiola e scoppia: "CRAC!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CREAM = Color3.fromRGB(250, 248, 235)
	local ORANGE = Color3.fromRGB(255, 150, 40)

	local function squirt(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[2] or ORANGE)
		local bottle = S.model(item, { height = 2.4 })
		local st = { aim = S.dir(u, ps.aim), squeeze = 0 }
		S.remove(bottle, 2.6)
		S.loop(function(dt, t)
			if not (bottle.Parent and u.alive) then
				return false
			end
			local side = Vector3.new(-st.aim.Z, 0, st.aim.X)
			local at = G.pos(u) + side * 2.2 + UP * (2.5 + math.sin(t * 4) * 0.2)
			-- il flacone si piega con il tappo verso il nemico e trema quando lo spremi
			local wob = st.squeeze * math.sin(t * 50) * 0.12
			S.place(bottle, CFrame.lookAt(at, at + st.aim + UP * 0.4) * CFrame.Angles(-math.pi / 2 + wob, 0, 0))
			return true
		end, 2.6)
		S.seq({ { 0.25, function()
			if not (u.alive and bottle.Parent) then
				return
			end
			local e = S.enemy(u, 45)
			local P = e and S.ground(G.pos(e)) or S.front(u, 12, ps.aim)
			st.aim = G.flatDir(G.pos(u), P)
			if st.aim.Magnitude < 0.5 then
				st.aim = S.dir(u, ps.aim)
			end
			local R = 3.2
			S.warn(P, R, 0.85, c)
			S.say(bottle, "PROTEZIONE 50... IN FACCIA!", c, 0.9)
			S.seq({
				{ 0.3, function()
					if not (u.alive and bottle.Parent) then
						return
					end
					st.squeeze = 1
					S.show("label", S.cf(bottle).Position + UP * 3, { tx = "SPREMUTA!", c = CREAM, size = 0.8 })
					local blob = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = CREAM, mat = "Glass", life = 1 })
					S.fly(blob, S.cf(bottle).Position + st.aim * 1.5, P + UP * 1, 0.55, 5, function()
						S.remove(blob)
						st.squeeze = 0
						if not u.alive then
							return
						end
						S.fx("pop", { pos = P + UP, r = 3, c = CREAM })
						S.show("label", P + UP * 6, { tx = "SPALMATO!", c = c, size = 1.1 })
						local n, list = S.hit(u, P, R, 6 * k, { knock = 0, fx = item.fx, bag = bag })
						for i = 1, #(list or {}) do
							S.status(list[i].u, "glue", 1.4)
						end
						-- il bozzolo di crema: si gonfia, diventa opaco, trema e scoppia
						local shell = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), cf = CFrame.new(P + UP * 2.5), color = CREAM, mat = "Glass", transp = 0.35, life = 1.6 })
						S.anim(0.25, function(a)
							if shell.Parent then
								shell.Size = Vector3.new(5, 6, 5) * S.ease.back(a)
							end
						end)
						S.warn(P, R + 0.8, 0.8, c)
						S.seq({
							{ 0.4, function()
								S.say(shell, "CRICK... CRICK...", Color3.fromRGB(200, 180, 140), 0.6)
								S.anim(0.6, function(a)
									if shell.Parent then
										shell.Transparency = 0.35 - 0.3 * a
										shell.Color = CREAM:Lerp(Color3.fromRGB(230, 210, 170), a)
										shell.CFrame = CFrame.new(P + UP * 2.5) * CFrame.Angles(0, 0, math.sin(a * 40) * 0.08)
									end
								end)
							end },
							{ 1.0, function()
								S.remove(shell)
								if not u.alive then
									return
								end
								S.show("label", P + UP * 6, { tx = "CRAC!", c = CREAM, size = 1.2 })
								S.show("props", P + UP * 2.5, { mode = "wedge", c = Color3.fromRGB(230, 210, 170), n = 10, size = 0.6 })
								S.hit(u, P, R + 0.8, 6 * k, { knock = 30, up = 14, fx = item.fx, bag = bag })
							end },
						})
					end)
				end },
				{ 1.9, function()
					if bottle.Parent then
						S.fade(bottle, 0.3)
					end
				end },
			})
		end } })
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			squirt(ps, item)
		end,
	}
end
