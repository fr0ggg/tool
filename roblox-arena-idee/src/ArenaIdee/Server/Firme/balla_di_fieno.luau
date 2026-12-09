-- BALLA DI FIENO (stella S, throw): la rotoballa che rotola giu' travolgendo tutto resta. In piu' accanto al
-- nemico piomba una BALLA QUADRATA pressata stretta stretta, legata con tre spaghi rossi: "STRETTA STRETTA...".
-- Trema tutta e gli spaghi saltano uno alla volta, "TIC!... TIC!... TIC!" (il cerchio e' l'avviso), finche'
-- il fieno pressato si rigonfia di colpo in un PAGLIAIO enorme e soffice: "SBOFF!", chi era vicino vola in aria
-- e resta lento, pieno di fili di paglia. Poi il pagliaio si sgonfia in una balletta minuscola: "PRESSATA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local HAY = Color3.fromRGB(225, 190, 90)
	local OCHRE = Color3.fromRGB(190, 140, 50)
	local TWINE = Color3.fromRGB(200, 40, 40)

	local function go(rec, spot, u)
		local item = rec.item
		local k = S.mul(item)
		local cH = item.colors[1] or HAY
		local cO = item.colors[2] or OCHRE
		local c = G.fxColor(item.fx, cO)
		local e = S.enemy(u, 55)
		local P = S.ground(e and G.pos(e) or spot)
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local Q = P - d * 2.5
		local L = 3.8
		local W, H, D = 3.4, 2.4, 4.6
		local bale = S.part({ size = Vector3.new(W, H, D), color = cH, mat = "Grass", life = L })
		local strings = {}
		for i = 1, 3 do
			strings[i] = S.part({ size = Vector3.new(W + 0.12, H + 0.12, 0.2), color = TWINE, mat = "Fabric", life = L })
		end
		local dome = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = cH, mat = "Grass", transp = 1, life = L })
		-- y = caduta, shake = tremolio, puff = gonfiore, gone[i] = spago saltato
		local st = { y = 12, shake = 0, puff = 1, gone = {}, hide = false }
		S.loop(function(dt, t)
			if not bale.Parent then
				return false
			end
			local wob = math.sin(t * 40) * 0.12 * st.shake
			local F = S.face(Q + UP * (st.y + H * st.puff / 2), d) * CFrame.Angles(0, wob, wob)
			bale.Size = Vector3.new(W * st.puff, H * st.puff, D * st.puff)
			bale.CFrame = F
			bale.Transparency = st.hide and 1 or 0
			for i = 1, 3 do
				if not st.gone[i] then
					strings[i].Size = Vector3.new(W * st.puff + 0.12, H * st.puff + 0.12, 0.2)
					strings[i].CFrame = F * CFrame.new(0, 0, (i - 2) * D * st.puff * 0.3)
				end
			end
			return true
		end, L)
		S.anim(0.3, function(a)
			st.y = 12 * (1 - a * a)
		end, function()
			S.fx("thud", { pos = Q, r = 3 })
			S.say(Q + UP * 4, "STRETTA STRETTA...", cO, 0.7)
			st.shake = 0.5
		end)
		S.seq({
			{ 0.5, function()
				S.warn(Q, 6.5, 1.25, c)
			end },
		})
		for i = 1, 3 do
			G.after(0.75 + (i - 1) * 0.3, function()
				if not bale.Parent then
					return
				end
				st.gone[i] = true
				st.shake = 0.5 + i * 0.35
				st.puff = 1 + i * 0.06
				local p0 = strings[i].Position
				local out = (i == 2) and (d * -1) or Vector3.new(-d.Z, 0, d.X) * (i - 2)
				S.fly(strings[i], p0, p0 + out * 6 + UP * 3, 0.4, 2, function()
					S.fade(strings[i], 0.2)
				end, 2)
				S.show("label", p0 + UP * 3, { tx = "TIC!", c = TWINE, size = 0.7 + i * 0.1 })
			end, "balla_di_fieno spago")
		end
		S.seq({
			{ 1.75, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				st.hide = true
				dome.Transparency = 0
				S.anim(0.25, function(a)
					local r = 3 + 11 * S.ease.back(a)
					dome.Size = Vector3.new(r, r * 0.8, r)
					dome.CFrame = CFrame.new(Q + UP * r * 0.25)
				end)
				S.show("label", Q + UP * 8, { tx = "SBOFF!", c = cH, size = 1.4 })
				S.show("confetti", Q + UP * 4, { c = cH, c2 = cO, n = 22, r = 6 })
				S.fx("poof", { c = cH, pos = Q + UP * 2, r = 6 })
				S.hit(u, Q, 6.5, 10 * k, { knock = 16, up = 34, slow = 2, fx = item.fx, bag = rec })
			end },
			{ 2.7, function()
				S.anim(0.4, function(a)
					local r = 14 - 12.8 * S.ease.inOut(a)
					dome.Size = Vector3.new(r, r * 0.8, r)
					dome.CFrame = CFrame.new(Q + UP * r * 0.25)
				end, function()
					S.say(dome, "PRESSATA!", cO, 0.6)
				end)
			end },
			{ 3.5, function()
				S.fade(dome, 0.25)
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			pcall(S.base, u, rec.item, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if S.alive(rec) and u.alive and u.root then
					go(rec, spot, u)
				end
			end, "balla_di_fieno")
		end,
	}
end
