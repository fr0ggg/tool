-- INSEGNANTE (stella D): davanti a te spunta la cattedra con il registro. Il righello si alza (cerchio
-- grande d'avviso) e sbatte sul legno: "SILENZIO!" e tutti i nemici vicini rallentano. Poi parte
-- l'interrogazione: sopra il nemico compare una domanda ("6x7=?") con la barra del TEMPO; allo scadere
-- un cerchio si blocca sotto i suoi piedi. Chi resta nel cerchio "risponde sbagliato" e si becca un gessetto in fronte
-- ("SBAGLIATO!"); chi scappa in tempo se la cava ("BRAVO..."). Due domande, poi la cattedra sparisce.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(130, 85, 50)
	local CHALK = Color3.fromRGB(250, 250, 245)
	local BOARD = Color3.fromRGB(40, 90, 60)
	local QUIZ = { "6x7=?", "15:3=?", "11+9=?", "8x4=?" }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 7
			rec.expires = G.now() + 7
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			dir = dir or S.dir(u)
			local red = G.fxColor(item.fx, item.colors[1] or Color3.fromRGB(150, 30, 40))
			local pos = S.ground(G.pos(u) + dir * 5)
			local cf = S.face(pos, dir)
			local top = S.part({ size = Vector3.new(5, 0.4, 2.4), color = WOOD, mat = "Wood", cf = cf * CFrame.new(0, 2.6, 0), life = 7.2 })
			local front = S.part({ size = Vector3.new(5, 2.4, 0.3), color = WOOD, mat = "Wood", cf = cf * CFrame.new(0, 1.2, -1.05), life = 7.2 })
			local book = S.part({ size = Vector3.new(1.6, 0.35, 1.2), color = red, cf = cf * CFrame.new(-1.2, 3, 0), life = 7.2 })
			local ruler = S.lid(top, { size = Vector3.new(0.25, 0.12, 3.2), pos = Vector3.new(1.4, 0.3, 0), hinge = Vector3.new(0, 0, 1.6), color = Color3.fromRGB(230, 200, 120) })
			S.show("smoke", pos, { c = BOARD, n = 6, r = 3 })
			S.say(top, "IN CLASSE!", CHALK, 0.8)
			-- il righello si alza e sbatte
			ruler:open(0.5, 100)
			S.warn(pos, 16, 0.7, red)
			S.seq({
				{ 0.7, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					ruler:close(0.1)
					S.show("label", top.Position + UP * 3, { tx = "SILENZIO!", c = CHALK, size = 1.3 })
					S.show("ring", pos, { c = CHALK, n = 2, r = 16 })
					S.shake(pos, 1)
					local list = S.targets(u.team, pos, 16)
					for i = 1, #list do
						S.status(list[i].u, "slow", 1.5, 0.5, u)
					end
				end },
			})

			local function ask(n)
				if not (S.alive(rec) and u.alive and top.Parent) then
					return
				end
				local e = S.enemy(u, 40)
				if not e then
					return
				end
				S.show("bubble", e, { tx = QUIZ[math.random(1, #QUIZ)], c = CHALK, dur = 1.4 })
				S.show("meter", e, { tx = "TEMPO", c = red, c2 = CHALK, dur = 0.8 })
				book.CFrame = book.CFrame * CFrame.Angles(0, 0.4, 0)
				-- tempo scaduto: la risposta si blocca dove sta il nemico (cerchio fermo), poi il gessetto
				local land
				G.after(0.8, function()
					if not (S.alive(rec) and u.alive and top.Parent and e.alive) then
						return
					end
					land = S.ground(G.pos(e))
					S.warn(land, 4, 0.6, CHALK)
					S.say(top, "TEMPO SCADUTO!", red, 0.7)
				end, "firma")
				G.after(1.15, function()
					if not (land and S.alive(rec) and u.alive and top.Parent) then
						return
					end
					local chalk = S.part({ shape = "Cylinder", size = Vector3.new(0.8, 0.25, 0.25), color = CHALK, life = 1 })
					S.fly(chalk, top.Position + UP, land + UP * 3, 0.25, 2, function()
						S.remove(chalk)
						if not u.alive then
							return
						end
						S.show("props", land + UP * 3, { mode = "cube", c = CHALK, n = 5, r = 2, size = 0.2 })
						local hit = S.hit(u, land, 4, 8 * k, { knock = 12, stun = 0.6, fx = item.fx, bag = rec })
						if hit > 0 then
							S.show("label", land + UP * 4, { tx = "SBAGLIATO!", c = red })
						else
							S.say(top, "BRAVO...", CHALK, 0.8)
						end
					end, 3)
				end, "firma")
			end

			S.seq({
				{ 1.5, function() ask(1) end },
				{ 3.5, function() ask(2) end },
				{ 5.8, function()
					if top.Parent then
						S.show("smoke", pos, { c = BOARD, n = 6, r = 3 })
						S.fade(top, 0.6)
						S.fade(front, 0.6)
						S.fade(book, 0.6)
					end
				end },
			})
		end,
	}
end
