-- TIMIDO (stella K, potere): ti vergogni e diventi piccolo piccolo e veloce, come sempre. In piu' da dietro
-- di te sbuca TIMIDINO, una pallina rosa con le guance rosse: "c-ciao...". Va in punta di piedi fino al
-- nemico nascosto dietro una foglia gigante, poi la abbassa: "...PIACERE!". Appena si sente guardato
-- arrossisce tantissimo (cerchio rosa): "IH! CHE VERGOGNA!", un'ondata tiepida incanta chi c'e', e al
-- "PUFF!" finale tutto il rossore scoppia in un'onda rosa che spinge via. Poi scappa via: "...scusa!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 190, 210)
	local BLUSH = Color3.fromRGB(255, 80, 120)
	local LEAF = Color3.fromRGB(90, 190, 80)
	local BLACK = Color3.fromRGB(40, 30, 40)

	local function shy(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cP = item.colors[1] or PINK
		local cB = item.colors[2] or BLUSH
		local c = G.fxColor(item.fx, cB)
		local life = 3
		G.after(0.2, function()
			if not (u.alive and u.root) then
				return
			end
			local e = S.enemy(u, 45)
			local P = S.ground(e and G.pos(e) or (G.pos(u) + S.dir(u, ps.aim) * 14))
			local d = G.flatDir(G.pos(u), P)
			if d.Magnitude < 0.1 then
				d = S.dir(u, ps.aim)
			end
			local function mk(spec)
				spec.life = life
				return S.part(spec)
			end
			local body = mk({ shape = "Ball", size = Vector3.new(1.8, 1.8, 1.8), color = cP })
			local bits = {
				{ mk({ shape = "Ball", size = Vector3.new(0.3, 0.3, 0.3), color = BLACK }), CFrame.new(-0.35, 0.25, -0.8) },
				{ mk({ shape = "Ball", size = Vector3.new(0.3, 0.3, 0.3), color = BLACK }), CFrame.new(0.35, 0.25, -0.8) },
				{ mk({ shape = "Ball", size = Vector3.new(0.45, 0.45, 0.45), color = cB, neon = true }), CFrame.new(-0.6, -0.1, -0.65) },
				{ mk({ shape = "Ball", size = Vector3.new(0.45, 0.45, 0.45), color = cB, neon = true }), CFrame.new(0.6, -0.1, -0.65) },
			}
			local leaf = mk({ size = Vector3.new(2.6, 3.2, 0.15), color = LEAF, mat = "Grass" })
			local stem = mk({ size = Vector3.new(0.15, 1.6, 0.15), color = LEAF:Lerp(Color3.new(0, 0, 0), 0.3) })
			-- st.at = dove sta, st.leaf = foglia alzata (1) o abbassata (0), st.blush = quanto e' rosso
			local st = { at = G.pos(u) - d * 1.6, leaf = 1, blush = 0 }
			S.loop(function(dt, t)
				if not body.Parent then
					return false
				end
				local shiver = math.sin(t * 40) * 0.05 * st.blush
				local cf = S.face(st.at + UP * 1.1, d) * CFrame.new(shiver, 0, 0)
				body.CFrame = cf
				body.Color = cP:Lerp(cB, st.blush * 0.6)
				for i = 1, #bits do
					bits[i][1].CFrame = cf * bits[i][2]
				end
				local lf = cf * CFrame.new(0.2, -0.6 + 1.2 * st.leaf, -1.3) * CFrame.Angles(-0.2 + (1 - st.leaf) * 1.1, 0, 0.1)
				leaf.CFrame = lf * CFrame.new(0, 0.6, 0)
				stem.CFrame = lf * CFrame.new(0, -1.4, 0)
				return t < life
			end, life)
			S.say(body, "c-ciao...", cB, 0.8)
			-- in punta di piedi, a saltini, dietro la foglia
			local from = st.at
			local stop = S.ground(P - d * 3)
			S.anim(0.9, function(a)
				st.at = from:Lerp(stop, S.ease.inOut(a)) + UP * math.abs(math.sin(a * math.pi * 5)) * 0.4
			end)
			S.seq({
				{ 0.4, function()
					S.warn(P, 4, 1, c)
				end },
				{ 1.0, function()
					S.anim(0.2, function(a)
						st.leaf = 1 - a
					end)
					S.say(body, "...PIACERE!", cP, 0.6)
				end },
				{ 1.4, function()
					if not u.alive then
						return
					end
					S.anim(0.3, function(a)
						st.blush = a
					end)
					S.say(body, "IH! CHE VERGOGNA!", cB, 0.8)
					S.show("ring", P + UP * 0.5, { c = cB, r = 4, dur = 0.4 })
					local _, list = S.hit(u, P, 4, 3 * k, { knock = 0, fx = item.fx, bag = bag })
					for i = 1, #(list or {}) do
						S.status(list[i].u, "charm", 1.2, 1, u)
					end
				end },
				{ 1.6, function()
					S.warn(P, 5, 0.6, c)
					S.show("smoke", body, { c = cP, n = 6 })
					st.leaf = 0
				end },
				{ 2.2, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6, { tx = "PUFF!", c = cB, size = 1.3 })
					S.show("ring", P + UP * 0.5, { c = cP, r = 5, n = 2, dur = 0.5 })
					S.flash(P, cB, 6)
					S.hit(u, P, 5, 7 * k, { knock = 22, up = 10, fx = item.fx, bag = bag })
					st.leaf = 1
					st.blush = 0.4
				end },
				{ 2.45, function()
					S.say(body, "...scusa!", cP, 0.5)
					local a0 = st.at
					local back = S.ground(G.pos(u))
					S.anim(0.35, function(a)
						st.at = a0:Lerp(back, a) + UP * math.sin(a * math.pi) * 3
					end)
				end },
				{ 2.75, function()
					S.show("smoke", body, { c = cP, n = 5 })
					S.fade(body, 0.2)
					S.fade(leaf, 0.2)
					S.fade(stem, 0.2)
					for i = 1, #bits do
						S.fade(bits[i][1], 0.2)
					end
				end },
			})
		end, "timido")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			shy(ps, item)
		end,
	}
end
