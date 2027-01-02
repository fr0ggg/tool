-- BATTICARNE (stella I, melee): i due colpi normali restano. Al primo colpo e poi ogni quarto, sotto il
-- nemico scivola un TAGLIERE di legno gigante (l'avviso) e sopra si alza un batticarne enorme a quadretti.
-- "TOC!" "TOC!": due colpi che lo inchiodano al tagliere, poi il batticarne si carica tremando e al
-- "TOC TOC... FETTINA!" lo spiana: il nemico resta piccolo e piatto per un po', con il tagliere a quadretti.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(200, 155, 100)
	local DARK = Color3.fromRGB(90, 60, 40)

	local function tenderize(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		local cM = item.colors[1] or Color3.fromRGB(190, 195, 205)
		local cW = item.colors[2] or WOOD
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 230, 120))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.5 then
			d = S.dir(u, ps.aim)
		end
		local R = 3.4 * sz
		-- il tagliere arriva strisciando da dietro il nemico
		local board = S.part({ size = Vector3.new(8 * sz, 0.5, 8 * sz), color = WOOD, mat = "WoodPlanks", life = 3.4 })
		S.anim(0.3, function(a)
			if board.Parent then
				board.CFrame = S.face(P + d * 10 * (1 - S.ease.out(a)) + UP * 0.25, d)
			end
		end)
		S.warn(P, R, 0.9, c)
		-- il batticarne: testa a quadretti e manico
		local head = S.part({ size = Vector3.new(3 * sz, 2.4 * sz, 2.4 * sz), color = cM, mat = "DiamondPlate", life = 3.4 })
		local stick = S.part({ size = Vector3.new(0.7, 0.7, 6 * sz), color = cW, mat = "Wood", life = 3.4 })
		local st = { y = 9, tilt = 0, shake = 0 }
		S.loop(function(dt, t)
			if not head.Parent then
				return false
			end
			local cf = S.face(P + UP * (st.y + 1.2 * sz), d) * CFrame.Angles(st.tilt + math.sin(t * 60) * 0.05 * st.shake, 0, 0)
			head.CFrame = cf
			stick.CFrame = cf * CFrame.new(0, 0.6, 3 * sz + 1)
			return true
		end, 3.4)
		S.say(head, "SUL TAGLIERE!", cM, 0.7)
		local function smash(dmg, txt, opts, deep)
			S.anim(0.12, function(a)
				st.y = 9 - (9 - 0.3) * a * a
				st.tilt = -0.5 * (1 - a)
			end, function()
				S.fx("thud", { pos = P, r = deep and 5 or 3 })
				S.show("label", P + UP * 6, { tx = txt, c = cM, size = deep and 1.3 or 1 })
				if u.alive then
					S.hit(u, P, R, dmg * k, opts)
				end
				S.anim(0.25, function(a)
					st.y = 0.3 + 8.7 * S.ease.out(a)
					st.tilt = -0.5 * a
				end)
			end)
		end
		S.seq({
			{ 0.9, function()
				smash(4, "TOC!", { knock = 0, stun = 0.35, fx = item.fx, bag = w })
			end },
			{ 1.3, function()
				smash(4, "TOC!", { knock = 0, stun = 0.6, fx = item.fx, bag = w })
				S.warn(P, R + 0.6, 0.8, c)
			end },
			{ 1.7, function()
				st.shake = 1
				S.say(head, "TOC TOC...", cM, 0.5)
			end },
			{ 2.2, function()
				st.shake = 0
				smash(8, "FETTINA!", { knock = 22, fx = item.fx, bag = w }, true)
				G.after(0.13, function()
					if e.alive and u.alive then
						S.status(e, "shrink", 2.5, 0.6, u)
					end
					-- l'impronta a quadretti sul tagliere
					if board.Parent then
						for i = 1, 4 do
							local off = Vector3.new((i % 2 == 0) and 0.9 or -0.9, 0.27, (i > 2) and 0.9 or -0.9) * sz
							S.part({ size = Vector3.new(1.2, 0.05, 1.2) * sz, cf = board.CFrame * CFrame.new(off), color = DARK, life = 1 })
						end
					end
					S.show("glyphs", P + UP * 2, { tx = "#", c = DARK, n = 6 })
				end, "batticarne impronta")
			end },
			{ 2.9, function()
				S.fade(head, 0.3)
				S.fade(stick, 0.3)
				S.fade(board, 0.4)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			tenderize(ps, item, w)
		end,
	}
end
