-- MANTIDE (stella F, arma): i doppi colpi a falce restano. Al primo colpo e poi ogni 3, accanto a te
-- spunta una mantide gigante immobile con le zampe raccolte ("..."): un filo verde punta il nemico e
-- sotto di lui si accende il cerchio. Poi SCATTA: le zampe a falce si allungano lontanissimo, lo
-- agganciano ("PRESO!") e lo tirano fino a lei, dove lo aspetta un doppio taglio "ZAC! ZAC!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(110, 230, 90)
	local LEAF = Color3.fromRGB(60, 150, 50)

	local function ambush(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.8, 1.5)
		local c = G.fxColor(item.fx, item.colors[1] or GREEN)
		local c2 = item.colors[2] or LEAF
		item.ready = math.max(item.ready or 0, G.now() + 1.5)
		local dir = S.dir(u, ps.aim)
		local right = Vector3.new(-dir.Z, 0, dir.X)
		local base = S.ground(G.pos(u) + right * 2.5 + dir * 1)
		local mantis = S.model(item, { height = 3.2 * sz })
		S.place(mantis, S.face(base, dir))
		S.remove(mantis, 1.9)
		local sh = base + UP * 2.4 * sz + dir * 0.6
		-- bersaglio bloccato subito: il nemico vicino o un punto davanti
		local e = S.enemy(u, 22)
		local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
		local toP = G.flatDir(sh, P)
		if toP.Magnitude < 0.1 then
			toP = dir
		end
		local arms = {}
		local blades = {}
		for i = 1, 2 do
			arms[i] = S.part({ size = Vector3.new(0.35, 0.35, 1), color = c2, life = 1.9 })
			blades[i] = S.part({ shape = "Wedge", size = Vector3.new(0.25, 0.6, 1.4 * sz), color = c, neon = true, life = 1.9 })
		end
		-- st.len = lunghezza delle zampe, st.tip = dove arrivano
		local st = { tip = nil, fold = 1 }
		local function draw()
			for i = 1, 2 do
				local off = right * ((i - 1.5) * 0.8)
				local from = sh + off
				local tip = st.tip and (st.tip + off * 0.5) or (from + UP * 1.2 * sz + dir * 0.4)
				local len = math.max(0.4, (tip - from).Magnitude)
				if arms[i].Parent then
					arms[i].Size = Vector3.new(0.35, 0.35, len)
					arms[i].CFrame = CFrame.lookAt((from + tip) / 2, tip)
				end
				if blades[i].Parent then
					blades[i].CFrame = CFrame.lookAt(tip, tip + toP + UP * 0.2) * CFrame.Angles(0, 0, math.pi * (i - 1)) * CFrame.new(0, 0, -0.5)
				end
			end
		end
		draw()
		S.say(mantis, "...", c, 0.6)
		-- il filo che punta e il cerchio d'avviso
		local thread = S.part({ size = Vector3.new(0.08, 0.08, (P - sh).Magnitude), cf = CFrame.lookAt((sh + P + UP) / 2, P + UP), color = c, neon = true, transp = 0.5, life = 0.6 })
		S.warn(P, 3.5, 0.6, c)
		S.warn(base + dir * 2.5, 4, 1.5, c)
		S.seq({
			{ 0.6, function()
				S.remove(thread)
				if not (u.alive and mantis.Parent) then
					return
				end
				-- lo scatto: le zampe arrivano al cerchio
				local tip0 = sh + UP * 1.2 * sz
				S.anim(0.12, function(a)
					st.tip = tip0:Lerp(P + UP * 1.5, a)
					draw()
				end, function()
					local _, list = S.hit(u, P, 3.5, 6 * k, { knock = 0, fx = item.fx, bag = w })
					local caught = list and list[1] and list[1].u
					if caught then
						S.status(caught, "stun", 0.7, 1, u)
						S.say(caught.model, "PRESO!", c, 0.7)
						-- tirato verso la mantide
						local pull = G.flatDir(G.pos(caught), base)
						G.knock(caught, pull * math.min(90, (G.pos(caught) - base).Magnitude * 6) + UP * 18)
					else
						S.say(mantis, "MANCATO?!", c, 0.6)
					end
					if caught and caught.model then
						S.fx("grab", { model = mantis, target = caught.model })
					end
					-- le zampe tornano indietro
					local back = st.tip
					S.anim(0.3, function(a)
						st.tip = back:Lerp(sh + dir * 2 + UP * 0.6, a)
						draw()
					end)
				end)
			end },
			{ 1.25, function()
				if not (u.alive and mantis.Parent) then
					return
				end
				local front = base + dir * 2.5
				for n = 1, 2 do
					G.after((n - 1) * 0.2, function()
						if not (u.alive and mantis.Parent) then
							return
						end
						S.fx("swing", { model = mantis, c = c, arc = 140, reach = 4 * sz, n = 2 })
						S.show("label", front + UP * (4 + n), { tx = "ZAC!", c = c })
						S.hit(u, front, 4, 4 * k, { knock = 30, fx = item.fx, bag = w })
						st.tip = front + UP * (n == 1 and 2.5 or 0.3) + right * (n == 1 and 1.5 or -1.5)
						draw()
					end, "mantide")
				end
			end },
			{ 1.7, function()
				if mantis.Parent then
					S.fade(mantis, 0.2)
				end
				for i = 1, 2 do
					S.remove(arms[i])
					S.remove(blades[i])
				end
			end },
		})
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return false
			end
			return ambush(ps, item, w)
		end,
	}
end
