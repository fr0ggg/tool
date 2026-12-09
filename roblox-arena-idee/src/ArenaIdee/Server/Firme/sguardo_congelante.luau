-- SGUARDO CONGELANTE (stella Q, beam): lo sguardo gelido che rallenta resta. Al primo sguardo e poi ogni
-- terzo, sopra il nemico arriva una nuvoletta che gli fa piovere addosso, "PIC... PIC...". Tu la fissi:
-- "ALT, GOCCE!", e la pioggia si FERMA A MEZZ'ARIA, ogni goccia diventa una perlina di ghiaccio sospesa
-- che luccica, e lui resta congelato li' sotto. Le perline tremano, "CRIC...", poi tu sbatti le palpebre
-- e cadono tutte insieme come una grandinata tintinnante: "TIN TIN TIN!" (il cerchio e' l'avviso).
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ICE = Color3.fromRGB(170, 225, 255)
	local FROST = Color3.fromRGB(110, 190, 255)
	local CLOUD = Color3.fromRGB(190, 200, 215)
	local RAIN = Color3.fromRGB(90, 150, 230)
	local ND = 10

	local function rain(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		w.rainBusy = G.now() + 2.4
		local k = S.mul(item)
		local cI = item.colors[1] or ICE
		local c = G.fxColor(item.fx, FROST)
		local P = S.ground(G.pos(e))
		local L = 2.4
		local H = 9
		local puffs = {}
		for i = 1, 3 do
			local off = Vector3.new((i - 2) * 1.6, (i == 2) and 0.5 or 0, 0)
			puffs[i] = S.part({ shape = "Ball", size = Vector3.new(2.6, 2, 2.6), color = CLOUD, life = L, cf = CFrame.new(P + UP * H + off) })
		end
		-- le gocce: ognuna col suo posto sotto la nuvola e la sua fase di caduta
		local drops = {}
		for i = 1, ND do
			local an = i * 2.4
			local r = 0.6 + (i % 4) * 0.7
			drops[i] = {
				p = S.part({ shape = "Ball", size = Vector3.new(0.3, 0.6, 0.3), color = RAIN, transp = 0.2, life = L }),
				off = Vector3.new(math.cos(an) * r, 0, math.sin(an) * r),
				ph = (i * 0.37) % 1,
				h = H - 1,
			}
		end
		local st = { mode = "rain", shake = 0 }
		S.loop(function(dt, t)
			if not puffs[1].Parent then
				return false
			end
			for i = 1, ND do
				local dr = drops[i]
				if dr.p.Parent then
					if st.mode == "rain" then
						dr.h = (H - 1) * (1 - ((t * 1.6 + dr.ph) % 1))
					end
					local jig = Vector3.new(math.sin(t * 40 + i), 0, math.cos(t * 37 + i)) * 0.08 * st.shake
					dr.p.CFrame = CFrame.new(P + dr.off + UP * dr.h + jig)
				end
			end
			return true
		end, L)
		S.say(P + UP * (H + 2), "PIC... PIC...", RAIN, 0.5)
		S.warn(P, 3.5, 0.6, c)
		S.seq({
			{ 0.6, function()
				if not u.alive then
					return
				end
				-- lo sguardo: due fili di brina dagli occhi alla pioggia, e le gocce si fermano
				local eye = G.pos(u) + UP * 1.6
				S.fx("line", { c = cI, from = eye, to = P + UP * 4, w = 0.25 })
				S.say(u.model, "ALT, GOCCE!", cI, 0.6)
				st.mode = "stop"
				for i = 1, ND do
					local dr = drops[i]
					dr.p.Size = Vector3.new(0.6, 0.6, 0.6)
					dr.p.Color = cI
					dr.p.Material = Enum.Material.Ice
				end
				S.show("sparkle", P + UP * 4, { c = cI, n = 10 })
				S.hit(u, P, 3.5, 3 * k, { knock = 0, freeze = 1.1, fx = item.fx, bag = w })
				S.warn(P, 3.8, 0.75, c)
			end },
			{ 0.9, function()
				st.shake = 1
				S.say(P + UP * 6, "CRIC...", cI, 0.5)
			end },
			{ 1.4, function()
				if u.alive then
					S.say(u.model, "...BATTO LE CIGLIA", cI, 0.5)
				end
			end },
			{ 1.55, function()
				st.shake = 0
				for i = 1, ND do
					local dr = drops[i]
					local h0 = dr.h
					S.anim(0.18 + (i % 3) * 0.02, function(a)
						dr.h = h0 * (1 - a * a)
					end, function()
						S.fade(dr.p, 0.3)
					end)
				end
				S.fade(puffs[1], 0.4)
				S.fade(puffs[2], 0.4)
				S.fade(puffs[3], 0.4)
			end },
			{ 1.75, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "TIN TIN TIN!", c = cI, size = 1.2 })
				S.show("props", P + UP, { mode = "ball", c = cI, n = 10, size = 0.4 })
				S.fx("pulse", { c = cI, pos = P + UP, r = 3.8 })
				S.hit(u, P, 3.8, 7 * k, { knock = 10, up = 8, slow = 1.5, fx = item.fx, bag = w })
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.rainBusy or 0) then
				return
			end
			rain(ps, item, w)
		end,
	}
end
